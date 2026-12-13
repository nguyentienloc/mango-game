import 'dart:convert';

import '../db/database.dart';

/// Region id -> palette colour id of one picture.
typedef ColoringFills = Map<String, String>;

/// The child's coloured pictures. A progress reset keeps them.
abstract interface class ColoringStore {
  /// Every saved picture by page id; a broken row reads as no picture.
  Future<Map<String, ColoringFills>> loadAll();

  /// Saves the picture; empty [fills] forget it.
  Future<void> save(String pageId, ColoringFills fills);
}

class DriftColoringStore implements ColoringStore {
  DriftColoringStore(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<Map<String, ColoringFills>> loadAll() async {
    final out = <String, ColoringFills>{};
    for (final row in await _db.select(_db.coloringPages).get()) {
      final fills = _decode(row.fills);
      if (fills.isNotEmpty) out[row.pageId] = fills;
    }
    return out;
  }

  static ColoringFills _decode(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return const {};
      return {
        for (final e in json.entries)
          if (e.value is String) e.key: e.value as String,
      };
    } on FormatException {
      return const {};
    }
  }

  @override
  Future<void> save(String pageId, ColoringFills fills) async {
    if (fills.isEmpty) {
      await (_db.delete(_db.coloringPages)..where((t) => t.pageId.equals(pageId))).go();
      return;
    }
    await _db
        .into(_db.coloringPages)
        .insertOnConflictUpdate(
          ColoringPagesCompanion.insert(pageId: pageId, fills: jsonEncode(fills), updatedAt: _clock()),
        );
  }
}

/// In-memory store for tests.
class MemoryColoringStore implements ColoringStore {
  MemoryColoringStore([Map<String, ColoringFills>? pages]) : pages = {...?pages};

  final Map<String, ColoringFills> pages;

  @override
  Future<Map<String, ColoringFills>> loadAll() async => {for (final e in pages.entries) e.key: {...e.value}};

  @override
  Future<void> save(String pageId, ColoringFills fills) async {
    if (fills.isEmpty) {
      pages.remove(pageId);
    } else {
      pages[pageId] = {...fills};
    }
  }
}
