import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/progress/item_stat.dart';
import 'package:xoai_castle/features/games/memory/memory_logic.dart';

import '../../support/fakes.dart';

void main() {
  final words = [
    for (final id in ['cat', 'dog', 'lion', 'duck', 'fish', 'bird', 'frog', 'bear', 'cow'])
      VocabItem(id: id, word: id, vi: 'con $id', emoji: '🐾', topic: 'animals', image: 'images/vocab/$id.png'),
  ];

  group('levels', () {
    test('pairs per level: 2, 3, 4, 6, 6', () {
      expect([for (var l = 1; l <= 5; l++) memoryPairCount(l)], [2, 3, 4, 6, 6]);
      expect([for (var l = 1; l <= 5; l++) memoryPairCount(l) * 2], [4, 6, 8, 12, 12]);
    });

    test('only level 5 matches pictures with words', () {
      expect([for (var l = 1; l <= 5; l++) memoryMatchesWords(l)], [false, false, false, false, true]);
    });

    test('level up when the wrong guesses are at most the pairs, up to level 5', () {
      expect(nextMemoryLevel(1, mismatches: 0, pairs: 2), 2);
      expect(nextMemoryLevel(1, mismatches: 2, pairs: 2), 2);
      expect(nextMemoryLevel(1, mismatches: 3, pairs: 2), 1);
      expect(nextMemoryLevel(3, mismatches: 4, pairs: 4), 4);
      expect(nextMemoryLevel(4, mismatches: 6, pairs: 6), 5);
      expect(nextMemoryLevel(4, mismatches: 7, pairs: 6), 4);
      expect(nextMemoryLevel(5, mismatches: 0, pairs: 6), 5);
    });

    test('a player with perfect memory levels up on every board, at every level', () {
      // Plays a found-pair-first strategy: a known pair is taken at once; otherwise an unseen
      // card, then its known partner or another unseen card.
      int play(MemoryBoard b, Random random) {
        final seen = <int, String>{};
        int? knownPair() {
          for (final e in seen.entries) {
            if (b.isMatched(e.key)) continue;
            if (seen.entries.any((o) => o.key != e.key && o.value == e.value && !b.isMatched(o.key))) return e.key;
          }
          return null;
        }

        List<int> unseen() => [for (var i = 0; i < b.cards.length; i++) if (!seen.containsKey(i)) i];
        while (!b.isComplete) {
          final known = knownPair();
          final first = known ?? (unseen()..shuffle(random)).first;
          final id = b.cards[first].item.id;
          seen[first] = id;
          expect(b.flip(first), FlipResult.first);
          final partner = seen.entries
              .where((e) => e.key != first && e.value == id && !b.isMatched(e.key))
              .map((e) => e.key)
              .firstOrNull;
          final second = partner ?? (unseen()..shuffle(random)).first;
          seen[second] = b.cards[second].item.id;
          if (b.flip(second) == FlipResult.mismatch) b.hideOpen();
        }
        return b.mismatches;
      }

      final random = Random(42);
      for (var level = 1; level <= memoryMaxLevel; level++) {
        for (var game = 0; game < 500; game++) {
          final b = MemoryBoard(buildMemoryDeck(level: level, words: words, random: random));
          final misses = play(b, random);
          expect(nextMemoryLevel(level, mismatches: misses, pairs: b.pairCount), min(level + 1, memoryMaxLevel),
              reason: 'level $level game $game: $misses misses for ${b.pairCount} pairs');
        }
      }
    });

    test('the level is the mastery of memory:level; no stat (or a reset) is level 1', () async {
      expect(memoryLevelKey, 'memory:level');
      expect(memoryLevelOf(const {}), 1);
      expect(memoryLevelOf({memoryLevelKey: const ItemStat(key: memoryLevelKey, mastery: 3)}), 4);
      expect(memoryLevelOf({memoryLevelKey: const ItemStat(key: memoryLevelKey, mastery: 9)}), 5);
      final store = MemoryItemStatsStore();
      expect(await loadMemoryLevel(store), 1);
      await saveMemoryLevel(store, 3, DateTime(2026, 12, 13));
      expect(store.stats[memoryLevelKey]!.mastery, 2);
      expect(await loadMemoryLevel(store), 3);
      store.stats.clear();
      expect(await loadMemoryLevel(store), 1);
    });
  });

  group('deck', () {
    test('each level deals its pairs: every picked word twice, all different words', () {
      for (var level = 1; level <= 4; level++) {
        final deck = buildMemoryDeck(level: level, words: words, random: Random(level));
        expect(deck, hasLength(memoryPairCount(level) * 2));
        final ids = deck.map((c) => c.item.id).toList();
        expect(ids.toSet(), hasLength(memoryPairCount(level)));
        for (final id in ids.toSet()) {
          expect(ids.where((i) => i == id), hasLength(2));
        }
        expect(deck.any((c) => c.isWord), isFalse);
      }
    });

    test('level 5: 12 cards, each word once as a picture and once as a word card', () {
      final deck = buildMemoryDeck(level: 5, words: words, random: Random(5));
      expect(deck, hasLength(12));
      expect(deck.where((c) => c.isWord), hasLength(6));
      for (final id in deck.map((c) => c.item.id).toSet()) {
        final pair = deck.where((c) => c.item.id == id).toList();
        expect(pair.map((c) => c.isWord).toSet(), {true, false});
      }
    });

    test('the deck is shuffled and different words come up in different games', () {
      final a = buildMemoryDeck(level: 4, words: words, random: Random(1));
      final b = buildMemoryDeck(level: 4, words: words, random: Random(2));
      expect(a.map((c) => c.item.id).toList(), isNot(b.map((c) => c.item.id).toList()));
      final seen = <String>{};
      for (var s = 0; s < 20; s++) {
        seen.addAll(buildMemoryDeck(level: 1, words: words, random: Random(s)).map((c) => c.item.id));
      }
      expect(seen.length, greaterThan(4));
      // Not dealt as pairs side by side every time.
      final adjacent = [
        for (var s = 0; s < 20; s++)
          () {
            final d = buildMemoryDeck(level: 4, words: words, random: Random(s));
            return [for (var i = 0; i < d.length; i += 2) d[i].item.id == d[i + 1].item.id].every((x) => x);
          }(),
      ];
      expect(adjacent.every((x) => x), isFalse);
    });
  });

  group('board', () {
    MemoryBoard board() => MemoryBoard(const [
          MemoryCard(item: VocabItem(id: 'cat', word: 'cat', vi: 'mèo', emoji: '🐱', topic: 'a')),
          MemoryCard(item: VocabItem(id: 'dog', word: 'dog', vi: 'chó', emoji: '🐶', topic: 'a')),
          MemoryCard(item: VocabItem(id: 'cat', word: 'cat', vi: 'mèo', emoji: '🐱', topic: 'a')),
          MemoryCard(item: VocabItem(id: 'dog', word: 'dog', vi: 'chó', emoji: '🐶', topic: 'a')),
        ]);

    test('two alike stay face up; the board is done when every pair is found', () {
      final b = board();
      expect(b.flip(0), FlipResult.first);
      expect(b.isFaceUp(0), isTrue);
      expect(b.flip(2), FlipResult.match);
      expect(b.isMatched(0) && b.isMatched(2), isTrue);
      expect(b.waiting, isFalse);
      expect(b.isComplete, isFalse);
      expect(b.flip(1), FlipResult.first);
      expect(b.flip(3), FlipResult.match);
      expect(b.isComplete, isTrue);
      expect(b.flips, 4);
      expect(b.mismatches, 0);
      expect(b.firstTries, 2);
    });

    test('two different wait to be turned back; a third card cannot be flipped meanwhile', () {
      final b = board();
      expect(b.flip(0), FlipResult.first);
      expect(b.flip(1), FlipResult.mismatch);
      expect(b.waiting, isTrue);
      expect(b.flip(2), FlipResult.ignored);
      expect(b.isFaceUp(2), isFalse);
      expect(b.flips, 2);
      b.hideOpen();
      expect(b.waiting, isFalse);
      expect(b.isFaceUp(0) || b.isFaceUp(1), isFalse);
      expect(b.mismatches, 1);
      expect(b.flip(2), FlipResult.first);
    });

    test('a face-up or found card cannot be flipped again', () {
      final b = board();
      b.flip(0);
      expect(b.flip(0), FlipResult.ignored);
      b.flip(2);
      expect(b.flip(0), FlipResult.ignored);
      expect(b.flip(2), FlipResult.ignored);
      expect(b.flips, 2);
    });

    test('first tries: one per pair, minus one for every two wrong guesses, never below 0', () {
      final b = board();
      void miss() {
        b.flip(0);
        b.flip(1);
        b.hideOpen();
      }

      miss();
      expect(b.firstTries, 2);
      miss();
      expect(b.firstTries, 1);
      miss();
      miss();
      expect(b.firstTries, 0);
      miss();
      miss();
      expect(b.firstTries, 0);
    });
  });
}
