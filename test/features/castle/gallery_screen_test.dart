import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/coloring/coloring_store.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/features/castle/castle_screen.dart';
import 'package:xoai_castle/features/castle/gallery_screen.dart';
import 'package:xoai_castle/features/games/coloring/coloring_picture.dart';

import '../../support/fakes.dart';
import '../../support/test_app.dart';

void main() {
  late ContentBundle content;

  setUpAll(() async {
    content = await ContentRepository(FileContentSource('content')).load();
  });

  Future<void> settle(WidgetTester tester, [int steps = 5]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the castle has a 🖼️ button that says "Phòng tranh" and opens the gallery', (tester) async {
    final tts = FakeTts();
    await tester.pumpWidget(testApp(content: content, tts: tts, home: const CastleScreen()));
    await settle(tester);
    await tester.tap(find.byKey(const Key('castle-gallery')));
    await settle(tester, 6);
    expect(tts.texts, contains('Phòng tranh'));
    expect(find.byType(GalleryScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('gallery-back')));
    await settle(tester, 6);
    expect(find.byType(CastleScreen), findsOneWidget);
    expect(find.byType(GalleryScreen), findsNothing);
  });

  testWidgets('an empty gallery says to go and colour', (tester) async {
    final tts = FakeTts();
    await tester.pumpWidget(testApp(content: content, tts: tts, home: const GalleryScreen()));
    await settle(tester);
    expect(find.byKey(const Key('gallery-empty')), findsOneWidget);
    expect(tts.texts, ['Chưa có tranh nào, mình đi tô màu nhé!']);
  });

  testWidgets('shows only the coloured pictures, in picker order; a tap shows one big', (tester) async {
    final tts = FakeTts();
    final store = MemoryColoringStore({
      'house': {'roof': 'red'},
      'snowman': {'hat': 'blue', 'scarf': 'green'},
    });
    await tester.pumpWidget(testApp(content: content, tts: tts, coloring: store, home: const GalleryScreen()));
    await settle(tester);
    expect(tts.texts, isEmpty);
    final tiles = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('gallery-page-'));
    expect([for (final e in tiles.evaluate()) (e.widget.key! as ValueKey<String>).value], ['gallery-page-snowman', 'gallery-page-house']);
    await tester.tap(find.byKey(const Key('gallery-page-house')));
    await settle(tester);
    final big = find.descendant(of: find.byKey(const Key('gallery-view')), matching: find.byType(ColoringPicture));
    expect(tester.widget<ColoringPicture>(big).fills, {'roof': 'red'});
    expect(tester.getSize(big).width, greaterThan(300));
    await tester.tap(find.byKey(const Key('gallery-view')));
    await settle(tester);
    expect(find.byKey(const Key('gallery-view')), findsNothing);
  });
}
