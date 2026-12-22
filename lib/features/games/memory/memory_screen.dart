import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/reward_controller.dart';
import '../../../core/session/session_store.dart';
import '../../../core/time.dart';
import '../../../core/voice/say_capped.dart';
import '../../../core/voice/utterances.dart';
import '../../../core/voice/voice_service.dart';
import '../../../shared/big_button.dart';
import '../../../shared/character_view.dart';
import '../../../shared/counter_pill.dart';
import '../../../shared/noel_background.dart';
import '../../../shared/prompt_help.dart';
import '../../reward/reward_screen.dart';
import 'memory_card_view.dart';
import 'memory_logic.dart';

/// 🃏 Lật thẻ: flip two cards to find a pair of the same picture. Elsa says each card's English
/// word. Levels: 4, 6, 8 and 12 cards, then 12 cards pairing each picture with its word.
/// A board cleared with at most one wrong guess per pair moves up a level.
class MemoryScreen extends ConsumerStatefulWidget {
  const MemoryScreen({super.key});

  /// Two different cards stay up this long before they turn back.
  static const hideDelay = Duration(seconds: 1);

  @override
  ConsumerState<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends ConsumerState<MemoryScreen> with PromptHelp {
  MemoryBoard? _board;
  int _level = 1;
  late final DateTime _startedAt;

  /// True before the board is dealt and while a found pair is praised: taps are ignored.
  bool _busy = true;

  /// The board is cleared and being saved: leaving is blocked.
  bool _finishing = false;

  Timer? _hideTimer;

  VoiceService get _voice => ref.read(voiceProvider);

  /// Set when we pop ourselves (🏠 or error): those say their own phrase.
  bool _leavingByUs = false;

  void _onPopInvoked(bool didPop, Object? result) {
    if (didPop && !_leavingByUs) _voice.say('go_home');
  }

  @override
  void initState() {
    super.initState();
    _startedAt = ref.read(clockProvider)();
    _guard(_start);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (e, st) {
      debugPrint('Memory error: $e\n$st');
      if (!mounted) return;
      _leavingByUs = true;
      await _voice.say('error_home');
      if (mounted) Navigator.of(context).pop();
    }
  }

  String get _promptId => memoryMatchesWords(_level) ? 'memory_prompt_words' : 'memory_prompt';

  Future<void> _start() async {
    _level = await loadMemoryLevel(ref.read(itemStatsStoreProvider));
    final deck = buildMemoryDeck(level: _level, words: ref.read(contentProvider).vocab, random: ref.read(randomProvider));
    if (deck.length < memoryPairCount(_level) * 2) throw StateError('not enough vocabulary words for level $_level');
    if (!mounted) return;
    setState(() {
      _board = MemoryBoard(deck);
      _busy = false;
    });
    await askThenHelp(_promptId, say: () => _voice.say(_promptId), help: () => _voice.sayWithHelp(_promptId));
  }

  Future<void> _sayWord(int i) => _voice.say(memoryWordPhraseId, vars: memoryWordVars(_board!.cards[i].item));

  void _onTap(int i) {
    final board = _board;
    if (_busy || board == null) return;
    final result = board.flip(i);
    if (result == FlipResult.ignored) return;
    setState(() {});
    switch (result) {
      case FlipResult.ignored:
        return;
      case FlipResult.first:
        _sayWord(i);
      case FlipResult.mismatch:
        _sayWord(i);
        _hideTimer = Timer(MemoryScreen.hideDelay, () {
          if (!mounted) return;
          setState(board.hideOpen);
        });
      case FlipResult.match:
        _busy = true;
        _guard(() => _onMatch(i));
    }
  }

  Future<void> _onMatch(int i) async {
    await _sayWord(i);
    if (!mounted) return;
    await _voice.say('memory_match');
    if (!mounted) return;
    if (_board!.isComplete) {
      await _finish();
      return;
    }
    setState(() => _busy = false);
  }

  Future<void> _finish() async {
    cancelHelp();
    setState(() => _finishing = true);
    final board = _board!;
    final now = ref.read(clockProvider)();
    final firstTries = board.firstTries;
    await ref.read(sessionStoreProvider).add(SessionRecord(
          date: dayKey(_startedAt),
          game: 'memory',
          startedAt: _startedAt,
          durationSec: now.difference(_startedAt).inSeconds,
          correct: firstTries,
          total: board.pairCount,
        ));
    final next = nextMemoryLevel(_level, mismatches: board.mismatches, pairs: board.pairCount);
    if (next != _level) await saveMemoryLevel(ref.read(itemStatsStoreProvider), next, now);
    final outcome = await ref.read(rewardStateProvider.notifier).completeRound(firstTries);
    if (!mounted) return;
    if (next != _level) await sayCapped(_voice, 'memory_level_up');
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => RewardScreen(outcome: outcome)));
  }

  @override
  Widget build(BuildContext context) {
    final board = _board;
    if (board == null) {
      return PopScope(
        onPopInvokedWithResult: _onPopInvoked,
        child: const Scaffold(body: NoelBackground(child: Center(child: CircularProgressIndicator()))),
      );
    }
    final found = [for (var i = 0; i < board.cards.length; i++) board.isMatched(i)].where((m) => m).length ~/ 2;
    return PopScope(
      canPop: !_finishing,
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        body: NoelBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    BigButton(
                      emoji: '🏠',
                      size: 56,
                      onTap: () {
                        if (_finishing) return;
                        _leavingByUs = true;
                        _voice.say('go_home');
                        Navigator.of(context).pop();
                      },
                    ),
                    const Spacer(),
                    CounterPill('$found/${board.pairCount}', fontSize: 20),
                  ],
                ),
              ),
              Expanded(child: _grid(board)),
              SizedBox(
                height: 104,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      key: const Key('memory-elsa'),
                      onTap: () {
                        if (!_finishing) _voice.sayWithHelp(_promptId);
                      },
                      child: const CharacterView(id: 'elsa', size: 100),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The cards in as many columns (2-4) as makes them biggest, at most 150 dp.
  Widget _grid(MemoryBoard board) {
    const pad = 12.0;
    const gap = 10.0;
    final n = board.cards.length;
    return LayoutBuilder(builder: (context, c) {
      var cols = 2;
      var side = 0.0;
      for (var k = 2; k <= 4; k++) {
        final rows = (n / k).ceil();
        final s = min((c.maxWidth - pad * 2 - gap * (k - 1)) / k, (c.maxHeight - pad * 2 - gap * (rows - 1)) / rows);
        if (s > side) {
          side = s;
          cols = k;
        }
      }
      side = side.clamp(0.0, 150.0);
      final rows = (n / cols).ceil();
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) const SizedBox(height: gap),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = r * cols; i < min(n, (r + 1) * cols); i++) ...[
                    if (i > r * cols) const SizedBox(width: gap),
                    MemoryCardView(
                      index: i,
                      card: board.cards[i],
                      faceUp: board.isFaceUp(i),
                      matched: board.isMatched(i),
                      side: side,
                      onTap: () => _onTap(i),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      );
    });
  }
}
