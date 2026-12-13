import 'dart:math';

import '../../../core/content/models.dart';
import '../../../core/progress/item_stat.dart';
import '../../../core/progress/item_stats_store.dart';

/// The one stat the memory game keeps: its level, as the mastery 0..4 of this key (level 1..5).
/// Reset progress wipes item stats, so it goes back to level 1.
const memoryLevelKey = 'memory:level';
const memoryMaxLevel = 5;

/// Pairs on the board for [level]: 4, 6, 8, 12 and 12 cards.
int memoryPairCount(int level) => switch (level.clamp(1, memoryMaxLevel)) {
      1 => 2,
      2 => 3,
      3 => 4,
      _ => 6,
    };

/// Level 5 pairs each picture with a card that shows its English word.
bool memoryMatchesWords(int level) => level >= memoryMaxLevel;

/// One level up when the board was cleared with at most one wrong guess (two different
/// cards turned up) per pair, up to [memoryMaxLevel]. Unseen cards can't be known, so even a
/// perfect memory needs some wrong guesses; with one per pair it always levels up.
int nextMemoryLevel(int level, {required int mismatches, required int pairs}) =>
    mismatches <= pairs ? min(level + 1, memoryMaxLevel) : level;

int memoryLevelOf(Map<String, ItemStat> stats) => (stats[memoryLevelKey]?.mastery ?? 0).clamp(0, memoryMaxLevel - 1) + 1;

Future<int> loadMemoryLevel(ItemStatsStore store) async => memoryLevelOf(await store.loadByPrefix(memoryLevelKey));

Future<void> saveMemoryLevel(ItemStatsStore store, int level, DateTime now) =>
    store.save(ItemStat(key: memoryLevelKey, mastery: level.clamp(1, memoryMaxLevel) - 1, lastSeen: now));

/// A card: [item]'s picture, or (level 5) its English word in big letters.
/// Two cards make a pair when they are of the same word.
class MemoryCard {
  const MemoryCard({required this.item, this.isWord = false});

  final VocabItem item;
  final bool isWord;
}

/// The cards for a game on [level]: [memoryPairCount] different words, each dealt twice, shuffled.
List<MemoryCard> buildMemoryDeck({required int level, required List<VocabItem> words, required Random random}) {
  final picked = ([...words]..shuffle(random)).take(memoryPairCount(level));
  final words5 = memoryMatchesWords(level);
  return [
    for (final w in picked) ...[MemoryCard(item: w), MemoryCard(item: w, isWord: words5)],
  ]..shuffle(random);
}

enum FlipResult { ignored, first, match, mismatch }

/// The cards on the table and which of them are face up.
class MemoryBoard {
  MemoryBoard(this.cards);

  final List<MemoryCard> cards;
  final _found = <int>{};

  /// Face up but not found yet: one card, or two different ones waiting to be turned back.
  final _open = <int>[];

  /// Every card turned face up.
  int flips = 0;

  /// Two different cards turned up together.
  int mismatches = 0;

  int get pairCount => cards.length ~/ 2;
  bool isFaceUp(int i) => _found.contains(i) || _open.contains(i);
  bool isMatched(int i) => _found.contains(i);

  /// Two different cards are up: no other card may be flipped until [hideOpen].
  bool get waiting => _open.length == 2;
  bool get isComplete => _found.length == cards.length;

  /// One per pair, minus one for every two wrong guesses, at least 0.
  int get firstTries => max(0, pairCount - mismatches ~/ 2);

  FlipResult flip(int i) {
    if (waiting || isFaceUp(i) || i < 0 || i >= cards.length) return FlipResult.ignored;
    flips++;
    if (_open.isEmpty) {
      _open.add(i);
      return FlipResult.first;
    }
    final other = _open.single;
    if (cards[other].item.id == cards[i].item.id) {
      _found.addAll([other, i]);
      _open.clear();
      return FlipResult.match;
    }
    _open.add(i);
    mismatches++;
    return FlipResult.mismatch;
  }

  /// Turns two different cards back down.
  void hideOpen() => _open.clear();
}
