import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/coloring/coloring_store.dart';
import 'package:xoai_castle/core/content/coloring.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/progress/item_stat.dart';
import 'package:xoai_castle/features/games/coloring/coloring_logic.dart';
import 'package:xoai_castle/features/games/coloring/coloring_palette_ui.dart';
import 'package:xoai_castle/features/games/coloring/coloring_picker_screen.dart';
import 'package:xoai_castle/features/games/coloring/coloring_picture.dart';
import 'package:xoai_castle/features/games/coloring/coloring_screen.dart';
import 'package:xoai_castle/features/reward/reward_screen.dart';

import '../../support/fakes.dart';
import '../../support/test_app.dart';

/// A unit-box point well inside [regionId] where it is the topmost region.
Offset pointIn(ColoringPage page, String regionId) {
  const n = 120;
  const d = 0.012;
  final inside = <Offset>[];
  for (var i = 0; i < n; i++) {
    for (var j = 0; j < n; j++) {
      final x = (i + 0.5) / n;
      final y = (j + 0.5) / n;
      bool here(double px, double py) => page.regionAt(px, py)?.id == regionId;
      if (here(x, y) && here(x - d, y) && here(x + d, y) && here(x, y - d) && here(x, y + d)) inside.add(Offset(x, y));
    }
  }
  expect(inside, isNotEmpty, reason: '${page.id}/$regionId');
  return inside[inside.length ~/ 2];
}

/// Some other region than [regionId] of [page].
String otherRegion(ColoringPage page, String regionId) => page.regions.firstWhere((r) => r.id != regionId).id;

void main() {
  late ContentBundle content;

  setUpAll(() async {
    content = await ContentRepository(FileContentSource('content')).load();
  });

  ColoringPage page(String id) => content.coloring.firstWhere((p) => p.id == id);

  Future<void> settle(WidgetTester tester, [int steps = 10]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapRegion(WidgetTester tester, ColoringPage p, String regionId) async {
    final rect = tester.getRect(find.byKey(const Key('coloring-picture')));
    final u = pointIn(p, regionId);
    await tester.tapAt(rect.topLeft + Offset(u.dx * rect.width, u.dy * rect.height));
    await tester.pump();
  }

  Map<String, String> shownFills(WidgetTester tester) =>
      tester.widget<ColoringPicture>(find.byKey(const Key('coloring-picture'))).fills;

  /// Opens [ColoringScreen] on top of a placeholder home, as the picker does.
  Future<void> pumpColoring(
    WidgetTester tester,
    FakeTts tts, {
    required ColoringPage p,
    bool guided = false,
    ColoringFills saved = const {},
    MemoryColoringStore? store,
    MemorySessionStore? sessions,
    MemoryRewardStore? rewards,
  }) async {
    await tester.pumpWidget(testApp(
      content: content,
      tts: tts,
      coloring: store,
      sessions: sessions,
      rewards: rewards,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => ColoringScreen(page: p, guided: guided, saved: saved),
              )),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pump();
    await settle(tester, 6);
  }

  group('picker', () {
    testWidgets('shows the ten pictures, coloured ones coloured, and asks to pick one', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore({
        'cat': {'tail': 'pink'},
      });
      await tester.pumpWidget(testApp(content: content, tts: tts, coloring: store, home: const ColoringPickerScreen()));
      await settle(tester, 3);
      expect(tts.texts, contains('Xoài chọn tranh muốn tô nào!'));
      for (final p in content.coloring) {
        await tester.scrollUntilVisible(find.byKey(Key('coloring-page-${p.id}')), 100);
        final pic = tester.widget<ColoringPicture>(
          find.descendant(of: find.byKey(Key('coloring-page-${p.id}')), matching: find.byType(ColoringPicture)),
        );
        expect(pic.fills, p.id == 'cat' ? {'tail': 'pink'} : isEmpty);
      }
    });

    testWidgets('the mode buttons switch between free and guided and say so', (tester) async {
      final tts = FakeTts();
      await tester.pumpWidget(testApp(content: content, tts: tts, home: const ColoringPickerScreen()));
      await settle(tester, 3);
      await tester.tap(find.byKey(const Key('coloring-mode-guided')));
      await settle(tester, 2);
      expect(tts.texts.last, 'Tô theo lời Elsa');
      await tester.tap(find.byKey(const Key('coloring-page-snowman')));
      await settle(tester, 6);
      final screen = tester.widget<ColoringScreen>(find.byType(ColoringScreen));
      expect([screen.guided, screen.page.id], [true, 'snowman']);
      expect(find.byKey(const Key('coloring-elsa')), findsOneWidget);

      Navigator.of(tester.element(find.byType(ColoringScreen))).pop();
      await settle(tester, 6);
      await tester.tap(find.byKey(const Key('coloring-mode-free')));
      await settle(tester, 2);
      expect(tts.texts.last, 'Tô tự do');
      await tester.tap(find.byKey(const Key('coloring-page-cat')));
      await settle(tester, 6);
      expect(tester.widget<ColoringScreen>(find.byType(ColoringScreen)).guided, isFalse);
      expect(find.byKey(const Key('coloring-done')), findsOneWidget);
    });

    testWidgets('a picture saved in the game shows coloured back in the picker', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore();
      await tester.pumpWidget(testApp(content: content, tts: tts, coloring: store, home: const ColoringPickerScreen()));
      await settle(tester, 3);
      await tester.tap(find.byKey(const Key('coloring-page-snowman')));
      await settle(tester, 6);
      await tapRegion(tester, page('snowman'), 'hat');
      await tester.tap(find.byKey(const Key('coloring-done')));
      await settle(tester, 10);
      expect(find.byType(ColoringScreen), findsNothing);
      final pic = tester.widget<ColoringPicture>(
        find.descendant(of: find.byKey(const Key('coloring-page-snowman')), matching: find.byType(ColoringPicture)),
      );
      expect(pic.fills, {'hat': 'red'});
    });
  });

  group('free colouring', () {
    testWidgets('a crayon says its colour in Vietnamese and English; a tap fills the whole region', (tester) async {
      final tts = FakeTts();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman);
      await tester.tap(find.byKey(const Key('coloring-color-blue')));
      await settle(tester, 2);
      expect(tts.texts.sublist(tts.texts.length - 2), ['Màu xanh dương', 'Blue!']);
      await tapRegion(tester, snowman, 'scarf');
      expect(shownFills(tester), {'scarf': 'blue'});
      await tester.tap(find.byKey(const Key('coloring-color-red')));
      await tester.pump();
      await tapRegion(tester, snowman, 'hat');
      await tapRegion(tester, snowman, 'buttons');
      expect(shownFills(tester), {'scarf': 'blue', 'hat': 'red', 'buttons': 'red'});
      expect(find.text('3/${snowman.regions.length}'), findsOneWidget);
      await settle(tester, 3);
    });

    testWidgets('↩ undoes one step at a time and 🗑 clears everything (and can be undone)', (tester) async {
      final tts = FakeTts();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman, saved: const {'head': 'pink'});
      expect(shownFills(tester), {'head': 'pink'});
      await tapRegion(tester, snowman, 'hat');
      await tapRegion(tester, snowman, 'head');
      expect(shownFills(tester), {'head': 'red', 'hat': 'red'});
      await tester.tap(find.byKey(const Key('coloring-undo')));
      await tester.pump();
      expect(shownFills(tester), {'head': 'pink', 'hat': 'red'});
      await tester.tap(find.byKey(const Key('coloring-clear')));
      await tester.pump();
      expect(shownFills(tester), isEmpty);
      await tester.tap(find.byKey(const Key('coloring-undo')));
      await tester.pump();
      expect(shownFills(tester), {'head': 'pink', 'hat': 'red'});
    });

    testWidgets('✅ on an unfinished picture saves it, says so and goes back without a round', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore();
      final sessions = MemorySessionStore();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman, store: store, sessions: sessions);
      await tapRegion(tester, snowman, 'nose');
      await tester.tap(find.byKey(const Key('coloring-done')));
      await settle(tester, 10);
      expect(store.pages, {
        'snowman': {'nose': 'red'},
      });
      expect(tts.texts, contains('Tranh đẹp quá! Elsa cất vào phòng tranh nhé!'));
      expect(find.byType(ColoringScreen), findsNothing);
      expect(find.byType(RewardScreen), findsNothing);
      expect(sessions.records, isEmpty);
    });

    testWidgets('✅ on a picture coloured all over earns a round: +5 and the reward screen', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore();
      final sessions = MemorySessionStore();
      final rewards = MemoryRewardStore();
      final gift = page('gift');
      await pumpColoring(tester, tts, p: gift, store: store, sessions: sessions, rewards: rewards);
      for (final (i, r) in gift.regions.indexed) {
        await tester.tap(find.byKey(Key('coloring-color-${coloringPalette[i % 9].id}')));
        await tester.pump();
        await tapRegion(tester, gift, r.id);
      }
      expect(find.text('${gift.regions.length}/${gift.regions.length}'), findsOneWidget);
      await tester.tap(find.byKey(const Key('coloring-done')));
      await settle(tester, 10);
      expect(find.byType(RewardScreen), findsOneWidget);
      expect(store.pages['gift'], hasLength(gift.regions.length));
      expect(sessions.records.single.game, 'coloring');
      expect(rewards.state.snowflakesTotal, 5);
    });

    testWidgets('a finished picture opened again, recoloured and ✅ earns nothing', (tester) async {
      final tts = FakeTts();
      final gift = page('gift');
      final done = {for (final r in gift.regions) r.id: 'blue'};
      final store = MemoryColoringStore({'gift': done});
      final sessions = MemorySessionStore();
      final rewards = MemoryRewardStore();
      await pumpColoring(tester, tts, p: gift, saved: done, store: store, sessions: sessions, rewards: rewards);
      await tapRegion(tester, gift, 'box');
      await tester.tap(find.byKey(const Key('coloring-done')));
      await settle(tester, 10);
      expect(find.byType(RewardScreen), findsNothing);
      expect(find.byType(ColoringScreen), findsNothing);
      expect(store.pages['gift']!['box'], 'red');
      expect(tts.texts, contains('Tranh đẹp quá! Elsa cất vào phòng tranh nhé!'));
      expect(sessions.records, isEmpty);
      expect(rewards.state.snowflakesTotal, 0);
    });

    for (final (paidAt, pays) in [(DateTime(2026, 11, 2, 8), false), (DateTime(2026, 11, 1, 20), true)]) {
      testWidgets('finishing a picture already paid ${pays ? 'yesterday earns' : 'today earns nothing'}', (tester) async {
        final tts = FakeTts();
        final gift = page('gift');
        final last = gift.regions.last.id;
        final almost = {
          for (final r in gift.regions)
            if (r.id != last) r.id: 'blue',
        };
        final stats = MemoryItemStatsStore();
        stats.stats['coloring:paid:gift'] = ItemStat(key: 'coloring:paid:gift', lastSeen: paidAt);
        final sessions = MemorySessionStore();
        await tester.pumpWidget(testApp(
          content: content,
          tts: tts,
          itemStats: stats,
          sessions: sessions,
          home: ColoringScreen(page: gift, saved: almost),
        ));
        await settle(tester, 6);
        await tapRegion(tester, gift, last);
        await tester.tap(find.byKey(const Key('coloring-done')));
        await settle(tester, 10);
        expect(find.byType(RewardScreen), pays ? findsOneWidget : findsNothing);
        expect(sessions.records, hasLength(pays ? 1 : 0));
        expect(stats.stats['coloring:paid:gift']!.lastSeen, pays ? DateTime(2026, 11, 2, 9) : paidAt);
      });
    }

    testWidgets('a picture coloured all white is finished and earns', (tester) async {
      final tts = FakeTts();
      final rewards = MemoryRewardStore();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman, rewards: rewards);
      await tester.tap(find.byKey(const Key('coloring-color-white')));
      await tester.pump();
      for (final r in snowman.regions) {
        await tapRegion(tester, snowman, r.id);
      }
      expect(find.text('${snowman.regions.length}/${snowman.regions.length}'), findsOneWidget);
      await tester.tap(find.byKey(const Key('coloring-done')));
      await settle(tester, 10);
      expect(find.byType(RewardScreen), findsOneWidget);
      expect(rewards.state.snowflakesTotal, 5);
    });

    testWidgets('✅ on an untouched picture just leaves: no praise, nothing saved', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore({
        'cat': {'tail': 'pink'},
      });
      final cat = page('cat');
      await pumpColoring(tester, tts, p: cat, store: store, saved: const {'tail': 'pink'});
      await tester.tap(find.byKey(const Key('coloring-done')));
      await settle(tester, 6);
      expect(find.byType(ColoringScreen), findsNothing);
      expect(tts.texts, isNot(contains('Tranh đẹp quá! Elsa cất vào phòng tranh nhé!')));
      expect(tts.texts.last, 'Về lâu đài nào!');
      expect(store.pages, {
        'cat': {'tail': 'pink'},
      });
    });

    testWidgets('🗑 then leaving without ✅ keeps the saved picture', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore({
        'cat': {'tail': 'pink'},
      });
      final cat = page('cat');
      await pumpColoring(tester, tts, p: cat, store: store, saved: const {'tail': 'pink'});
      await tester.tap(find.byKey(const Key('coloring-clear')));
      await tester.pump();
      expect(shownFills(tester), isEmpty);
      await tester.tap(find.byKey(const Key('coloring-home')));
      await settle(tester, 6);
      expect(find.byType(ColoringScreen), findsNothing);
      expect(store.pages, {
        'cat': {'tail': 'pink'},
      });
    });

    testWidgets('🗑 then ✅ removes the picture without praising it', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore({
        'cat': {'tail': 'pink'},
      });
      final cat = page('cat');
      await pumpColoring(tester, tts, p: cat, store: store, saved: const {'tail': 'pink'});
      await tester.tap(find.byKey(const Key('coloring-clear')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('coloring-done')));
      await settle(tester, 6);
      expect(find.byType(ColoringScreen), findsNothing);
      expect(store.pages, isEmpty);
      expect(tts.texts, isNot(contains('Tranh đẹp quá! Elsa cất vào phòng tranh nhé!')));
    });

    testWidgets('leaving with 🏠 keeps the picture', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore();
      final cat = page('cat');
      await pumpColoring(tester, tts, p: cat, store: store);
      await tapRegion(tester, cat, 'tail');
      await tester.tap(find.byKey(const Key('coloring-home')));
      await settle(tester, 6);
      expect(find.byType(ColoringScreen), findsNothing);
      expect(tts.texts.last, 'Về lâu đài nào!');
      expect(store.pages, {
        'cat': {'tail': 'red'},
      });
    });

    testWidgets('leaving without changes saves nothing', (tester) async {
      final tts = FakeTts();
      final store = MemoryColoringStore({
        'cat': {'tail': 'pink'},
      });
      final cat = page('cat');
      await pumpColoring(tester, tts, p: cat, store: store, saved: const {'tail': 'pink'});
      await tester.tap(find.byKey(const Key('coloring-home')));
      await settle(tester, 6);
      expect(store.pages, {
        'cat': {'tail': 'pink'},
      });
    });
  });

  group('colouring as Elsa says', () {
    /// The request Elsa made last: (region vi, colour vi).
    (String, String) lastAsk(FakeTts tts) {
      final i = tts.texts.lastIndexOf('Tô');
      return (tts.texts[i + 1], tts.texts[i + 3]);
    }

    ColoringRegion askedRegion(ColoringPage p, FakeTts tts) => p.regions.firstWhere((r) => r.vi == lastAsk(tts).$1);
    ColoringColor askedColor(FakeTts tts) => guidedColors.firstWhere((c) => c.vi == lastAsk(tts).$2);

    /// Picks a crayon and taps a region: by default the ones Elsa asked for last.
    Future<void> answer(WidgetTester tester, ColoringPage p, FakeTts tts, {String? region, String? color}) async {
      final r = region ?? askedRegion(p, tts).id;
      final c = color ?? askedColor(tts).id;
      await tester.tap(find.byKey(Key('coloring-color-$c')));
      await tester.pump();
      await tapRegion(tester, p, r);
    }

    testWidgets('Elsa asks in five parts; tapping Elsa asks again; the picture starts blank', (tester) async {
      final tts = FakeTts();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman, guided: true, saved: const {'hat': 'blue'});
      expect(shownFills(tester), isEmpty);
      final i = tts.texts.lastIndexOf('Tô');
      expect(tts.texts.sublist(i), ['Tô', askedRegion(snowman, tts).vi, 'màu', askedColor(tts).vi, 'nào!']);
      expect(find.text('1/5'), findsOneWidget);
      tts.spoken.clear();
      await tester.tap(find.byKey(const Key('coloring-elsa')));
      await settle(tester, 2);
      expect(tts.texts.first, 'Tô');
      await settle(tester, 3);
    });

    testWidgets('a region tapped before picking a crayon asks for a colour first', (tester) async {
      final tts = FakeTts();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman, guided: true);
      await tapRegion(tester, snowman, askedRegion(snowman, tts).id);
      await settle(tester, 2);
      expect(tts.texts.last, 'Chọn màu trước nha!');
      expect(shownFills(tester), isEmpty);
    });

    testWidgets('the wrong region or colour says so, asks again and fills nothing; two misses light up the region',
        (tester) async {
      final tts = FakeTts();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman, guided: true);
      final target = askedRegion(snowman, tts);
      final color = askedColor(tts);
      await answer(tester, snowman, tts, region: otherRegion(snowman, target.id), color: color.id);
      await settle(tester, 3);
      expect(tts.texts.contains('Chưa đúng chỗ rồi!'), isTrue);
      expect(tts.texts.sublist(tts.texts.length - 5), ['Tô', target.vi, 'màu', color.vi, 'nào!']);
      expect(shownFills(tester), isEmpty);
      expect(tester.widget<ColoringPicture>(find.byKey(const Key('coloring-picture'))).highlight, isNull);
      final mark = tts.texts.length;
      await answer(tester, snowman, tts, region: target.id, color: guidedColors.firstWhere((c) => c.id != color.id).id);
      await settle(tester, 3);
      expect(tts.texts.sublist(mark), contains('Chưa đúng màu rồi!'));
      expect(tts.texts.sublist(tts.texts.length - 5), ['Tô', target.vi, 'màu', color.vi, 'nào!']);
      expect(shownFills(tester), isEmpty);
      expect(tester.widget<ColoringPicture>(find.byKey(const Key('coloring-picture'))).highlight, target.id);
      await settle(tester, 3);
    });

    test('Elsa never asks for a region smaller than 1.5% of any shipped picture', () {
      for (final p in content.coloring) {
        for (var seed = 0; seed < 30; seed++) {
          final round = GuidedRound.build(p, Random(seed));
          expect(round.requests.length, inInclusiveRange(4, 5), reason: p.id);
          for (final q in round.requests) {
            expect(p.visibleAreas[q.region.id], greaterThanOrEqualTo(0.015), reason: '${p.id}/${q.region.id}');
          }
        }
      }
    });

    testWidgets('once the region glows, a tap just outside it (within 24 dp) counts', (tester) async {
      final tts = FakeTts();
      final snowman = page('snowman');
      await pumpColoring(tester, tts, p: snowman, guided: true);
      final target = askedRegion(snowman, tts);
      final color = askedColor(tts);
      final wrongColor = guidedColors.firstWhere((c) => c.id != color.id).id;
      await answer(tester, snowman, tts, color: wrongColor);
      await settle(tester, 3);
      await answer(tester, snowman, tts, color: wrongColor);
      await settle(tester, 3);
      expect(tester.widget<ColoringPicture>(find.byKey(const Key('coloring-picture'))).highlight, target.id);
      // A point on another region, 12..20 dp from the target.
      final rect = tester.getRect(find.byKey(const Key('coloring-picture')));
      final side = rect.width;
      Offset? near;
      for (var i = 0; i < 200 && near == null; i++) {
        for (var j = 0; j < 200; j++) {
          final x = (i + 0.5) / 200;
          final y = (j + 0.5) / 200;
          final under = snowman.regionAt(x, y);
          if (under == null || under.id == target.id) continue;
          if (snowman.isNear(target.id, x, y, 20 / side) && !snowman.isNear(target.id, x, y, 12 / side)) {
            near = Offset(x, y);
            break;
          }
        }
      }
      expect(near, isNotNull);
      await tester.tap(find.byKey(Key('coloring-color-${color.id}')));
      await tester.pump();
      final mark = tts.texts.length;
      await tester.tapAt(rect.topLeft + Offset(near!.dx * side, near.dy * side));
      await tester.pump();
      await settle(tester, 3);
      expect(tts.texts.sublist(mark), contains('Đúng rồi!'));
      expect(shownFills(tester), {target.id: color.id});
      await settle(tester, 15);
    });

    testWidgets('a right answer praises with the English name and fills; five make a round with the reward screen',
        (tester) async {
      final tts = FakeTts();
      final sessions = MemorySessionStore();
      final rewards = MemoryRewardStore();
      final store = MemoryColoringStore();
      final house = page('house');
      await pumpColoring(tester, tts, p: house, guided: true, sessions: sessions, rewards: rewards, store: store);
      final first = askedRegion(house, tts);
      final firstColor = askedColor(tts);
      final mark = tts.texts.length;
      await answer(tester, house, tts);
      await settle(tester, 3);
      final after = tts.texts.sublist(mark);
      expect(after.sublist(after.indexOf('Đúng rồi!'), after.indexOf('Đúng rồi!') + 2), ['Đúng rồi!', '${first.en}!']);
      expect(shownFills(tester), {first.id: firstColor.id});
      await settle(tester, 15);
      expect(find.text('2/5'), findsOneWidget);
      // One miss on the second request: a retry, not a first try.
      final second = askedRegion(house, tts);
      await answer(tester, house, tts, region: house.regions.firstWhere((r) => r.id != first.id && r.id != second.id).id);
      await settle(tester, 5);
      for (var i = 1; i < 5; i++) {
        await answer(tester, house, tts);
        await settle(tester, 20);
      }
      expect(find.byType(RewardScreen), findsOneWidget);
      final record = sessions.records.single;
      expect([record.game, record.correct, record.total], ['coloring', 4, 5]);
      expect(rewards.state.snowflakesTotal, 4 + 5);
      // Guided colouring never touches the saved pictures.
      expect(store.pages, isEmpty);
    });
  });

  group('layout', () {
    for (final guided in [false, true]) {
      testWidgets('fits a 360x640 phone (${guided ? 'guided' : 'free'}): picture square and all crayons on screen',
          (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final tts = FakeTts();
        await pumpColoring(tester, tts, p: page('elsa'), guided: guided);
        expect(tester.takeException(), isNull);
        const screen = Rect.fromLTWH(0, 0, 360, 640);
        final pic = tester.getRect(find.byKey(const Key('coloring-picture')));
        expect(pic.width, closeTo(pic.height, 0.5));
        expect(pic.width, greaterThan(300));
        for (final c in coloringPalette) {
          final r = tester.getRect(find.byKey(Key('coloring-color-${c.id}')));
          expect(screen.contains(r.topLeft) && screen.contains(r.bottomRight), isTrue, reason: c.id);
          expect(r.width, greaterThanOrEqualTo(48));
          expect(r.top, greaterThan(pic.bottom));
        }
        for (final key in guided ? ['coloring-home', 'coloring-elsa'] : ['coloring-home', 'coloring-undo', 'coloring-clear', 'coloring-done']) {
          final r = tester.getRect(find.byKey(Key(key)));
          expect(screen.contains(r.topLeft) && screen.contains(r.bottomRight), isTrue, reason: key);
          expect(r.bottom, lessThanOrEqualTo(pic.top));
        }
      });
    }

    testWidgets('the picker fits a 360x640 phone', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(content: content, tts: FakeTts(), home: const ColoringPickerScreen()));
      await settle(tester, 3);
      expect(tester.takeException(), isNull);
      for (final key in ['coloring-mode-free', 'coloring-mode-guided', 'coloring-page-snowman', 'coloring-page-christmas_tree']) {
        final r = tester.getRect(find.byKey(Key(key)));
        expect(r.right, lessThanOrEqualTo(360), reason: key);
        expect(r.left, greaterThanOrEqualTo(0), reason: key);
      }
    });
  });
}
