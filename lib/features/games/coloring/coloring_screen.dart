import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/reward_controller.dart';
import '../../../core/coloring/coloring_store.dart';
import '../../../core/content/coloring.dart';
import '../../../core/progress/item_stat.dart';
import '../../../core/session/session_store.dart';
import '../../../core/time.dart';
import '../../../core/voice/say_capped.dart';
import '../../../core/voice/voice_service.dart';
import '../../../shared/big_button.dart';
import '../../../shared/character_view.dart';
import '../../../shared/counter_pill.dart';
import '../../../shared/noel_background.dart';
import '../../../shared/prompt_help.dart';
import '../../reward/reward_screen.dart';
import 'coloring_logic.dart';
import 'coloring_palette_ui.dart';
import 'coloring_picture.dart';
import 'palette_bar.dart';

/// 🎨 One picture to colour. Free ([guided] false): pick a crayon, tap a region; ↩ undo,
/// 🗑 clear, ✅ saves (finishing an unfinished picture also earns a round, once per picture a
/// day). Leaving saves a recoloured picture too, but never wipes it.
/// Guided: Elsa asks for 5 regions in given colours ("Tô cái mũ màu đỏ nào!") on a blank
/// copy of the picture; the saved picture is not touched.
class ColoringScreen extends ConsumerStatefulWidget {
  const ColoringScreen({super.key, required this.page, this.guided = false, this.saved = const {}});

  final ColoringPage page;
  final bool guided;

  /// The picture as saved before (free mode starts from it).
  final ColoringFills saved;

  @override
  ConsumerState<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends ConsumerState<ColoringScreen> with PromptHelp {
  late final FillBoard _board = FillBoard(widget.guided ? const {} : widget.saved);
  GuidedRound? _round;
  late String? _color = widget.guided ? null : coloringPalette.first.id;
  late final DateTime _startedAt;

  /// Guided: true while Elsa praises a right answer (and before the first request).
  bool _busy = false;

  /// The round is being saved / the picture stored: leaving is blocked.
  bool _finishing = false;

  /// Bumped by every guided tap, so a "try again" line still finishing doesn't re-ask
  /// over the feedback for a newer tap.
  int _feedback = 0;

  /// Set when we pop ourselves (🏠, ✅, error): those say their own phrase.
  bool _leavingByUs = false;

  VoiceService get _voice => ref.read(voiceProvider);

  @override
  void initState() {
    super.initState();
    _startedAt = ref.read(clockProvider)();
    if (widget.guided) {
      _round = GuidedRound.build(widget.page, ref.read(randomProvider));
      _busy = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _busy = false);
        _guard(_ask);
      });
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (e, st) {
      debugPrint('Coloring error: $e\n$st');
      if (!mounted) return;
      _leavingByUs = true;
      await _voice.say('error_home');
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _ask() => askThenHelp('coloring_ask', say: _sayAsk, help: _sayAskWithHelp);

  Future<void> _sayAsk() => _voice.say('coloring_ask', vars: _askVars);
  Future<void> _sayAskWithHelp() => _voice.sayWithHelp('coloring_ask', vars: _askVars);

  Map<String, String> get _askVars {
    final q = _round!.current;
    return coloringAskVars(q.region, q.color);
  }

  /// Free mode keeps a changed picture when the child leaves without ✅. Runs while the
  /// route is popping (still mounted); the list of saved pictures reloads afterwards.
  /// An emptied picture (🗑) is not saved: only ✅ removes a picture from the gallery.
  void _saveOnLeave() {
    if (widget.guided || !_board.changed || _board.fills.isEmpty) return;
    final container = ProviderScope.containerOf(context, listen: false);
    ref.read(coloringStoreProvider).save(widget.page.id, _board.fills).then(
          (_) => container.invalidate(coloredPagesProvider),
          onError: (Object e) => debugPrint('Coloring save failed: $e'),
        );
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (!didPop || _leavingByUs) return;
    _saveOnLeave();
    _voice.say('go_home');
  }

  void _home() {
    if (_finishing) return;
    _leavingByUs = true;
    _saveOnLeave();
    _voice.say('go_home');
    Navigator.of(context).pop();
  }

  void _pickColor(ColoringColor c) {
    if (_finishing) return;
    setState(() => _color = c.id);
    _voice.say('coloring_color', vars: coloringColorVars(c));
  }

  void _onRegion(ColoringRegion region) {
    if (_finishing) return;
    final color = _color;
    if (!widget.guided) {
      if (color != null && _board.fill(region.id, color)) setState(() {});
      return;
    }
    if (_busy) return;
    final token = ++_feedback;
    if (color == null) {
      _voice.sayWithHelp('coloring_pick_color');
      return;
    }
    _guard(() => _guidedTap(region, color, token));
  }

  Future<void> _guidedTap(ColoringRegion region, String color, int token) async {
    final round = _round!;
    final result = round.tap(region.id, color);
    switch (result) {
      case GuidedTap.ignored:
        return;
      case GuidedTap.wrongRegion:
      case GuidedTap.wrongColor:
        setState(() {}); // The hint may light up.
        await _voice.say(result == GuidedTap.wrongRegion ? 'coloring_wrong_region' : 'coloring_wrong_color');
        if (mounted && token == _feedback) await (round.showHint ? _sayAskWithHelp() : _sayAsk());
        return;
      case GuidedTap.correct:
        cancelHelp();
        setState(() {
          _board.fill(region.id, color);
          _busy = true;
        });
        await Future.wait([
          _voice.say('coloring_right', vars: coloringRightVars(region)),
          Future<void>.delayed(const Duration(milliseconds: 1200)),
        ]);
        if (!mounted) return;
        if (round.isLast) {
          await _finishGuided();
          return;
        }
        setState(() {
          round.next();
          _busy = false;
        });
        await _ask();
    }
  }

  Future<void> _recordRound({required int correct, required int total}) async {
    final now = ref.read(clockProvider)();
    await ref.read(sessionStoreProvider).add(SessionRecord(
          date: dayKey(_startedAt),
          game: 'coloring',
          startedAt: _startedAt,
          durationSec: now.difference(_startedAt).inSeconds,
          correct: correct,
          total: total,
        ));
  }

  Future<void> _finishGuided() async {
    setState(() => _finishing = true);
    final round = _round!;
    await _recordRound(correct: round.firstTryCount, total: round.requests.length);
    final outcome = await ref.read(rewardStateProvider.notifier).completeRound(round.firstTryCount);
    if (!mounted) return;
    await Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => RewardScreen(outcome: outcome, popToRoot: true)));
  }

  /// Whether a finished picture still earns today: one round per picture a day.
  Future<bool> _claimPaidToday(DateTime now) async {
    final key = coloringPaidKey(widget.page.id);
    final store = ref.read(itemStatsStoreProvider);
    final last = (await store.loadByPrefix(key))[key]?.lastSeen;
    if (last != null && dayKey(last) == dayKey(now)) return false;
    await store.save(ItemStat(key: key, lastSeen: now));
    return true;
  }

  /// ✅ in free mode: save; turning an unfinished picture into a finished one in this visit
  /// also earns a round (once per picture a day). Untouched: just leave.
  void _done() {
    if (_finishing) return;
    if (!_board.changed) {
      _home();
      return;
    }
    _guard(() async {
      setState(() => _finishing = true);
      final page = widget.page;
      final finished = !FillBoard(widget.saved).isComplete(page) && _board.isComplete(page);
      await ref.read(coloringStoreProvider).save(page.id, _board.fills);
      ref.invalidate(coloredPagesProvider);
      final earned = finished && await _claimPaidToday(ref.read(clockProvider)());
      if (!mounted) return;
      _leavingByUs = true;
      if (!earned) {
        // An emptied picture is gone from the gallery: nothing to praise.
        if (_board.fills.isEmpty) {
          _voice.say('go_home');
        } else {
          await sayCapped(_voice, 'coloring_saved');
        }
        if (mounted) Navigator.of(context).pop();
        return;
      }
      await _recordRound(correct: _board.filledCount(widget.page), total: widget.page.regions.length);
      final outcome = await ref.read(rewardStateProvider.notifier).completeRound(0);
      if (!mounted) return;
      await Navigator.of(context)
          .pushReplacement(MaterialPageRoute<void>(builder: (_) => RewardScreen(outcome: outcome, popToRoot: true)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final round = _round;
    final hint = round != null && !round.isFinished && round.showHint ? round.current.region.id : null;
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
                    BigButton(key: const Key('coloring-home'), emoji: '🏠', size: 52, onTap: _home),
                    const SizedBox(width: 8),
                    if (round == null)
                      CounterPill('${_board.filledCount(widget.page)}/${widget.page.regions.length}', fontSize: 18)
                    else
                      CounterPill('${(round.index + 1).clamp(1, round.requests.length)}/${round.requests.length}', fontSize: 18),
                    const Spacer(),
                    if (round == null) ...[
                      BigButton(
                        key: const Key('coloring-undo'),
                        emoji: '↩️',
                        size: 52,
                        enabled: _board.canUndo,
                        onTap: () {
                          if (!_finishing && _board.undo()) setState(() {});
                        },
                      ),
                      const SizedBox(width: 8),
                      BigButton(
                        key: const Key('coloring-clear'),
                        emoji: '🗑️',
                        size: 52,
                        enabled: _board.fills.isNotEmpty,
                        onTap: () {
                          if (!_finishing && _board.clear()) setState(() {});
                        },
                      ),
                      const SizedBox(width: 8),
                      BigButton(key: const Key('coloring-done'), emoji: '✅', size: 52, onTap: _done),
                    ] else
                      GestureDetector(
                        key: const Key('coloring-elsa'),
                        onTap: () {
                          if (!_busy && !_finishing) _sayAskWithHelp();
                        },
                        child: const CharacterView(id: 'elsa', size: 60),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: ColoringPicture(
                        key: const Key('coloring-picture'),
                        page: widget.page,
                        fills: _board.fills,
                        highlight: hint,
                        onRegionTap: _onRegion,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
                child: PaletteBar(selected: _color, onPick: _pickColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
