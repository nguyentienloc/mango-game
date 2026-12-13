import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/progress/item_stat.dart';
import 'package:xoai_castle/features/games/memory/memory_card_view.dart';
import 'package:xoai_castle/features/games/memory/memory_logic.dart';
import 'package:xoai_castle/features/games/memory/memory_screen.dart';
import 'package:xoai_castle/features/reward/reward_screen.dart';

import '../../support/fakes.dart';
import '../../support/test_app.dart';

const _levelUp = 'Lên cấp rồi! Giỏi quá!';
const _match = 'Giống nhau rồi!';
const _prompt = 'Tìm hai thẻ giống nhau nào!';
const _promptWords = 'Tìm hình và chữ giống nhau nào!';

void main() {
  late ContentBundle content;

  setUpAll(() async {
    content = await ContentRepository(FileContentSource('content')).load();
  });

  MemoryItemStatsStore statsAt(int level) {
    final s = MemoryItemStatsStore();
    if (level > 1) s.stats[memoryLevelKey] = ItemStat(key: memoryLevelKey, mastery: level - 1);
    return s;
  }

  Future<void> settle(WidgetTester tester, [int steps = 10]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpGame(WidgetTester tester, FakeTts tts,
      {MemoryItemStatsStore? stats, MemorySessionStore? sessions, MemoryRewardStore? rewards}) async {
    await tester.pumpWidget(testApp(
      content: content,
      tts: tts,
      home: const MemoryScreen(),
      itemStats: stats,
      sessions: sessions,
      rewards: rewards,
    ));
    await tester.pump();
    await settle(tester, 5);
  }

  List<MemoryCardView> cards(WidgetTester tester) => tester.widgetList<MemoryCardView>(find.byType(MemoryCardView)).toList();

  String spoken(VocabItem w) => '${w.word[0].toUpperCase()}${w.word.substring(1)}!';

  /// Index pairs of the cards still face down, alike first.
  List<(int, int)> pairs(WidgetTester tester) {
    final all = cards(tester).where((c) => !c.faceUp).toList();
    final out = <(int, int)>[];
    final used = <int>{};
    for (final a in all) {
      if (used.contains(a.index)) continue;
      final b = all.firstWhere((c) => c.index != a.index && c.card.item.id == a.card.item.id);
      used.addAll([a.index, b.index]);
      out.add((a.index, b.index));
    }
    return out;
  }

  /// Two face-down cards that are not alike.
  (int, int) mismatch(WidgetTester tester) {
    final p = pairs(tester);
    return (p[0].$1, p[1].$1);
  }

  Future<void> flip(WidgetTester tester, int i) async {
    await tester.tap(find.byKey(Key('memory-card-$i')));
    await tester.pump();
  }

  Future<void> findPair(WidgetTester tester, (int, int) p) async {
    await flip(tester, p.$1);
    await settle(tester, 4);
    await flip(tester, p.$2);
    await settle(tester, 10);
  }

  Future<void> missOnce(WidgetTester tester) async {
    final (a, b) = mismatch(tester);
    await flip(tester, a);
    await settle(tester, 4);
    await flip(tester, b);
    await settle(tester, 15);
  }

  testWidgets('level 1: four cards face down with a Noel back; Elsa asks to find two alike', (tester) async {
    final tts = FakeTts();
    await pumpGame(tester, tts);
    expect(cards(tester), hasLength(4));
    expect(cards(tester).every((c) => !c.faceUp), isTrue);
    expect(find.byKey(const Key('memory-back')), findsNWidgets(4));
    expect(find.byIcon(Icons.ac_unit), findsNWidgets(4));
    expect(tts.texts.last, _prompt);
    // Tapping Elsa says it again.
    tts.spoken.clear();
    await tester.tap(find.byKey(const Key('memory-elsa')));
    await settle(tester, 2);
    expect(tts.texts, [_prompt]);
  });

  testWidgets('a flip turns the card over and Elsa says its English word', (tester) async {
    final tts = FakeTts();
    await pumpGame(tester, tts);
    final c = cards(tester).first;
    tts.spoken.clear();
    await flip(tester, c.index);
    await settle(tester, 4);
    expect(cards(tester).first.faceUp, isTrue);
    expect(find.byKey(Key('memory-face-${c.index}')), findsOneWidget);
    expect(tts.texts, [spoken(c.card.item)]);
    expect(tts.spoken.single.lang, 'en');
  });

  testWidgets('two alike stay face up with a short praise', (tester) async {
    final tts = FakeTts();
    await pumpGame(tester, tts);
    final (a, b) = pairs(tester).first;
    final word = cards(tester)[a].card.item;
    tts.spoken.clear();
    await findPair(tester, (a, b));
    expect(tts.texts, [spoken(word), spoken(word), _match]);
    expect(cards(tester)[a].faceUp && cards(tester)[b].faceUp, isTrue);
    expect(cards(tester)[a].matched && cards(tester)[b].matched, isTrue);
    await settle(tester, 20);
    expect(cards(tester)[a].faceUp && cards(tester)[b].faceUp, isTrue);
    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('two different turn back after 1 s; a third card cannot be flipped meanwhile', (tester) async {
    final tts = FakeTts();
    await pumpGame(tester, tts);
    final (a, b) = mismatch(tester);
    final third = cards(tester).firstWhere((c) => c.index != a && c.index != b).index;
    await flip(tester, a);
    await settle(tester, 4);
    await flip(tester, b);
    await tester.pump(const Duration(milliseconds: 300));
    tts.spoken.clear();
    await flip(tester, third);
    await tester.pump(const Duration(milliseconds: 300));
    expect(cards(tester)[third].faceUp, isFalse);
    expect(tts.texts, isEmpty);
    // 1 s after the second flip both are still up just before, and turned back right after.
    await tester.pump(const Duration(milliseconds: 350));
    expect(cards(tester)[a].faceUp && cards(tester)[b].faceUp, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(cards(tester)[a].faceUp || cards(tester)[b].faceUp, isFalse);
    await settle(tester, 4);
    expect(find.byKey(const Key('memory-back')), findsNWidgets(4));
    expect(tts.texts, isNot(contains(_match)));
    // Now a card flips again.
    await flip(tester, third);
    await settle(tester, 4);
    expect(cards(tester)[third].faceUp, isTrue);
  });

  testWidgets('a found card does nothing when tapped again', (tester) async {
    final tts = FakeTts();
    await pumpGame(tester, tts);
    final p = pairs(tester).first;
    await findPair(tester, p);
    await settle(tester, 10);
    tts.spoken.clear();
    await flip(tester, p.$1);
    await settle(tester, 4);
    expect(tts.texts, isEmpty);
  });

  testWidgets('a level 1 board cleared without a miss: +7 ❄️, level up said before the reward screen', (tester) async {
    final tts = FakeTts();
    final stats = statsAt(1);
    final sessions = MemorySessionStore();
    final rewards = MemoryRewardStore();
    await pumpGame(tester, tts, stats: stats, sessions: sessions, rewards: rewards);
    for (final p in pairs(tester)) {
      await findPair(tester, p);
    }
    await settle(tester, 40);
    expect(find.byType(RewardScreen), findsOneWidget);
    expect(find.text('+7 ❄️'), findsOneWidget);
    expect(tts.texts.where((t) => t == _levelUp), hasLength(1));
    expect(tts.texts.indexOf(_levelUp), greaterThan(tts.texts.lastIndexOf(_match)));
    expect(tts.texts.indexOf(_levelUp), lessThan(tts.texts.indexOf('Hoàn thành rồi! Xoài giỏi quá!')));
    final record = sessions.records.single;
    expect(record.game, 'memory');
    expect(record.correct, 2);
    expect(record.total, 2);
    expect(stats.stats[memoryLevelKey]!.mastery, 1);
    expect(stats.stats.keys, [memoryLevelKey]);
  });

  testWidgets('more wrong guesses than pairs: no level up, and one first try less for every two misses', (tester) async {
    final tts = FakeTts();
    final stats = statsAt(1);
    final sessions = MemorySessionStore();
    await pumpGame(tester, tts, stats: stats, sessions: sessions);
    // 3 misses > 2 pairs.
    await missOnce(tester);
    await missOnce(tester);
    await missOnce(tester);
    for (final p in pairs(tester)) {
      await findPair(tester, p);
    }
    await settle(tester, 40);
    expect(find.byType(RewardScreen), findsOneWidget);
    expect(find.text('+6 ❄️'), findsOneWidget);
    expect(tts.texts, isNot(contains(_levelUp)));
    expect(sessions.records.single.correct, 1);
    expect(stats.stats[memoryLevelKey], isNull);
  });

  testWidgets('as many misses as pairs is still a level up (3 misses for 3 pairs)', (tester) async {
    final tts = FakeTts();
    final stats = statsAt(2);
    await pumpGame(tester, tts, stats: stats);
    expect(cards(tester), hasLength(6));
    await missOnce(tester);
    await missOnce(tester);
    await missOnce(tester);
    for (final p in pairs(tester)) {
      await findPair(tester, p);
    }
    await settle(tester, 40);
    expect(find.byType(RewardScreen), findsOneWidget);
    // 3 pairs - 3 misses / 2 = 2 first tries.
    expect(find.text('+7 ❄️'), findsOneWidget);
    expect(tts.texts, contains(_levelUp));
    expect(stats.stats[memoryLevelKey]!.mastery, 2);
  });

  testWidgets('levels 3 and 4 deal 8 and 12 picture cards', (tester) async {
    for (final (level, n) in [(3, 8), (4, 12)]) {
      await pumpGame(tester, FakeTts(), stats: statsAt(level));
      expect(cards(tester), hasLength(n));
      expect(cards(tester).any((c) => c.card.isWord), isFalse);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('level 5 pairs each picture with a card showing its English word', (tester) async {
    final tts = FakeTts();
    await pumpGame(tester, tts, stats: statsAt(5));
    expect(tts.texts.last, _promptWords);
    final all = cards(tester);
    expect(all, hasLength(12));
    expect(all.where((c) => c.card.isWord), hasLength(6));
    final wordCard = all.firstWhere((c) => c.card.isWord);
    final picture = all.firstWhere((c) => !c.card.isWord && c.card.item.id == wordCard.card.item.id);
    tts.spoken.clear();
    await flip(tester, wordCard.index);
    await settle(tester, 4);
    // The word card shows the English word in big letters, and Elsa reads it.
    expect(find.descendant(of: find.byKey(Key('memory-face-${wordCard.index}')), matching: find.text(wordCard.card.item.word)), findsOneWidget);
    expect(tts.texts, [spoken(wordCard.card.item)]);
    await flip(tester, picture.index);
    await settle(tester, 10);
    expect(tts.texts.last, _match);
    expect(cards(tester)[picture.index].matched, isTrue);
  });

  testWidgets('level 5 is the top: a perfect board stays there and says no level up', (tester) async {
    final tts = FakeTts();
    final stats = statsAt(5);
    await pumpGame(tester, tts, stats: stats);
    for (final p in pairs(tester)) {
      await findPair(tester, p);
    }
    await settle(tester, 40);
    expect(find.byType(RewardScreen), findsOneWidget);
    expect(find.text('+11 ❄️'), findsOneWidget);
    expect(tts.texts, isNot(contains(_levelUp)));
    expect(stats.stats[memoryLevelKey]!.mastery, 4);
  });

  for (final level in [1, 4, 5]) {
    testWidgets('level $level fits a 360x640 phone: every card on screen, big enough and tappable', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpGame(tester, FakeTts(), stats: statsAt(level));
      expect(tester.takeException(), isNull);
      const screen = Rect.fromLTWH(0, 0, 360, 640);
      final elsa = tester.getRect(find.byKey(const Key('memory-elsa')));
      for (final c in cards(tester)) {
        final r = tester.getRect(find.byKey(Key('memory-card-${c.index}')));
        expect(screen.contains(r.topLeft) && screen.contains(r.bottomRight), isTrue, reason: 'card ${c.index} $r');
        expect(r.width, greaterThanOrEqualTo(80));
        expect(r.overlaps(elsa), isFalse);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a word card fits its word inside the card, even "Christmas tree" on a small card', (tester) async {
    final tree = content.vocab.firstWhere((w) => w.word == 'Christmas tree');
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: MemoryCardView(index: 0, card: MemoryCard(item: tree, isWord: true), faceUp: true, matched: false, side: 90, onTap: () {}),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    final card = tester.getRect(find.byKey(const Key('memory-face-0')));
    final text = find.text('Christmas tree');
    final r = Rect.fromPoints(tester.getTopLeft(text), tester.getBottomRight(text));
    expect(card.contains(r.topLeft) && card.contains(r.bottomRight), isTrue, reason: '$r in $card');
  });

  testWidgets('the home button leaves the game and says so', (tester) async {
    final tts = FakeTts();
    await tester.pumpWidget(testApp(
      content: content,
      tts: tts,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MemoryScreen())),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byType(MemoryScreen), findsOneWidget);
    await tester.tap(find.text('🏠'));
    await tester.pumpAndSettle();
    expect(find.byType(MemoryScreen), findsNothing);
    expect(tts.texts.last, 'Về lâu đài nào!');
  });
}
