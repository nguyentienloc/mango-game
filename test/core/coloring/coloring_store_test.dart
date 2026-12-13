import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/coloring/coloring_store.dart';
import 'package:xoai_castle/core/db/database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('saves, replaces and reads back pictures with the time they were saved', () async {
    var now = DateTime(2026, 12, 13, 9);
    final store = DriftColoringStore(db, clock: () => now);
    await store.save('snowman', {'hat': 'red', 'scarf': 'blue'});
    await store.save('cat', {'tail': 'pink'});
    now = DateTime(2026, 12, 13, 10);
    await store.save('snowman', {'hat': 'green'});

    expect(await store.loadAll(), {
      'snowman': {'hat': 'green'},
      'cat': {'tail': 'pink'},
    });
    final row = await (db.select(db.coloringPages)..where((t) => t.pageId.equals('snowman'))).getSingle();
    expect(row.updatedAt, DateTime(2026, 12, 13, 10));
  });

  test('saving no fills forgets the picture', () async {
    final store = DriftColoringStore(db);
    await store.save('snowman', {'hat': 'red'});
    await store.save('snowman', {});
    expect(await store.loadAll(), isEmpty);
    expect(await db.select(db.coloringPages).get(), isEmpty);
  });

  test('a broken row reads as no picture', () async {
    await db.into(db.coloringPages).insert(
      ColoringPagesCompanion.insert(pageId: 'bad', fills: '{oops', updatedAt: DateTime(2026)),
    );
    await db.into(db.coloringPages).insert(
      ColoringPagesCompanion.insert(pageId: 'list', fills: '[1]', updatedAt: DateTime(2026)),
    );
    await db.into(db.coloringPages).insert(
      ColoringPagesCompanion(pageId: const Value('mixed'), fills: const Value('{"hat":"red","x":3}'), updatedAt: Value(DateTime(2026))),
    );
    expect(await DriftColoringStore(db).loadAll(), {
      'mixed': {'hat': 'red'},
    });
  });

  test('the memory store behaves the same and hands out copies', () async {
    final store = MemoryColoringStore();
    await store.save('snowman', {'hat': 'red'});
    final all = await store.loadAll();
    all['snowman']!['hat'] = 'blue';
    expect((await store.loadAll())['snowman'], {'hat': 'red'});
    await store.save('snowman', {});
    expect(await store.loadAll(), isEmpty);
  });
}
