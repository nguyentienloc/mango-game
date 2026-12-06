import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/voice/voice_service.dart';
import '../../shared/big_button.dart';
import 'night_sky.dart';
import 'story_end_screen.dart';
import 'story_models.dart';
import 'story_player_screen.dart';
import 'story_run.dart';

/// The child picks a playlist, then ▶ plays it. Owns (and disposes) the [StoryRun].
///
/// Tapping a card adds it to the queue (a numbered badge: 1, 2, 3…); tapping it
/// again takes it out and the others renumber. With a count limit at most that
/// many can be picked (the other cards dim, a tap only buzzes); with a time
/// limit any number, but a story too long for the time left is dimmed. ▶ (off
/// while the queue is empty) pushes the player, which plays the whole queue and
/// then replaces itself with the end screen — the grid is not seen again. In
/// listen-only mode ▶ first asks for the notification permission.
///
/// On entry it checks the internet (offline → "no internet" end screen). Before
/// ▶ the session also ends — good-night screen — when the limit is reached or
/// nothing is left to pick (checked on entry and every tick), or with 🏠 / back.
class StoryGridScreen extends ConsumerStatefulWidget {
  const StoryGridScreen({super.key, required this.run});

  final StoryRun run;

  @override
  ConsumerState<StoryGridScreen> createState() => _StoryGridScreenState();
}

class _StoryGridScreenState extends ConsumerState<StoryGridScreen> {
  /// The internet check passed: the grid is shown and can be tapped.
  bool _ready = false;

  /// ▶ was pressed: from now on the player (then the end screen) runs the sitting.
  bool _playing = false;
  bool _ending = false;

  /// The chosen stories, in the order they will play.
  final List<Story> _queue = [];

  StoryRun get _run => widget.run;

  VoiceService get _voice => ref.read(voiceProvider);

  /// How many stories may be picked; null for no cap (time limit).
  int? get _cap => _run.session.storiesLeft;

  bool get _full {
    final cap = _cap;
    return cap != null && _queue.length >= cap;
  }

  @override
  void initState() {
    super.initState();
    _run.addListener(_onTick);
    unawaited(_start());
  }

  @override
  void dispose() {
    _run.removeListener(_onTick);
    _run.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final online = await ref.read(connectivityProbeProvider).online();
    if (!mounted || _ending) return;
    if (!online) {
      _end(StoryEndReason.offline);
      return;
    }
    setState(() => _ready = true);
    // Elsa asks for stories — not while the app is in the background.
    if (!_endIfDone() && StoryRun.appInForeground) unawaited(_voice.say('story_pick'));
  }

  void _onTick() {
    if (!mounted || !_ready || _playing || _ending) return;
    _endIfDone();
  }

  bool _endIfDone() {
    if (!_run.shouldEnd) return false;
    _end(StoryEndReason.finished);
    return true;
  }

  void _end(StoryEndReason reason) {
    if (_ending) return;
    _ending = true;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => StoryEndScreen(reason: reason)));
  }

  /// 🏠 or back: the session is over.
  void _home() {
    if (_playing) return;
    _end(StoryEndReason.finished);
  }

  /// Not picked and cannot be: the queue is full or the story is too long.
  bool _blocked(Story s) => !_queue.contains(s) && (_full || !_run.session.canPick(s));

  void _toggle(Story s) {
    if (!_ready || _playing || _ending) return;
    if (_queue.contains(s)) {
      setState(() => _queue.remove(s));
    } else if (_blocked(s)) {
      unawaited(HapticFeedback.lightImpact());
    } else {
      setState(() => _queue.add(s));
    }
  }

  Future<void> _play() async {
    if (!_ready || _playing || _ending || _queue.isEmpty) return;
    _playing = true;
    unawaited(_voice.stop());
    // Listen only plays on with the screen off, with a media notification.
    // A refusal is fine: the story still plays, just without the notification.
    if (_run.setup.mode == StoryViewMode.listen) await ref.read(notificationPermissionProvider).request();
    if (!mounted) return;
    final queue = List<Story>.unmodifiable(_queue);
    // The player ends the sitting itself: it replaces itself with the end screen.
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => StoryPlayerScreen(run: _run, queue: queue)));
  }

  String _remaining() {
    final session = _run.session;
    return switch (_run.setup.limit) {
      CountLimit() => 'Còn ${session.storiesLeft} truyện',
      TimeLimit() => 'Còn ${(session.timeLeft!.inSeconds / 60).ceil()} phút',
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home();
      },
      child: Scaffold(
        backgroundColor: NightColors.navy,
        body: NightSky(
          child: SafeArea(
            child: ListenableBuilder(
              listenable: _run,
              builder: (context, _) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Row(
                      children: [
                        BigButton(key: const Key('story-grid-home'), emoji: '🏠', size: 64, onTap: _home),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(fit: BoxFit.scaleDown, child: _RemainingPill(text: _remaining())),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _ready
                        ? _Grid(
                            stories: [
                              for (final s in _run.library.visible(topics: _run.setup.topics))
                                if (!_run.failedThisRun.contains(s.id)) s,
                            ],
                            order: (s) {
                              final i = _queue.indexOf(s);
                              return i < 0 ? null : i + 1;
                            },
                            blocked: _blocked,
                            onTap: _toggle,
                          )
                        : const Center(child: CircularProgressIndicator(color: Colors.white)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: BigButton(
                      key: const Key('story-play-queue'),
                      emoji: '▶️',
                      size: 80,
                      ring: NoelColors.green,
                      enabled: _ready && _queue.isNotEmpty,
                      onTap: _play,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RemainingPill extends StatelessWidget {
  const _RemainingPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('⏳', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Text(
            text,
            key: const Key('story-remaining'),
            style: const TextStyle(color: NightColors.text, fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.stories, required this.order, required this.blocked, required this.onTap});

  static const _pad = 12.0;
  static const _gap = 12.0;

  /// Room under the thumbnail for a two-line title.
  static const _titleHeight = 56.0;

  final List<Story> stories;

  /// A story's place in the queue (1-based); null when not picked.
  final int? Function(Story) order;
  final bool Function(Story) blocked;
  final void Function(Story) onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 2 * _pad - _gap) / 2;
        return GridView.builder(
          padding: const EdgeInsets.all(_pad),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: _gap,
            crossAxisSpacing: _gap,
            mainAxisExtent: tileWidth * 9 / 16 + _titleHeight,
          ),
          itemCount: stories.length,
          itemBuilder: (context, i) {
            final s = stories[i];
            return _StoryCard(story: s, order: order(s), dimmed: blocked(s), onTap: () => onTap(s));
          },
        );
      },
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story, required this.order, required this.dimmed, required this.onTap});

  final Story story;

  /// Place in the queue (1-based); null when not picked.
  final int? order;

  /// Cannot be picked now (queue full, or too long for the time left).
  final bool dimmed;
  final VoidCallback onTap;

  /// Behind the 📖 while the thumbnail is missing. Exhaustive: a new topic must get a colour.
  static Color _topicColor(StoryTopic t) => switch (t) {
    StoryTopic.fairyVi => const Color(0xFFFFCC80),
    StoryTopic.princess => const Color(0xFFB3E5FC),
    StoryTopic.english => const Color(0xFFC5E1A5),
    StoryTopic.labrador => const Color(0xFF90CAF9),
    StoryTopic.fairyWorld => const Color(0xFFF8BBD0),
    StoryTopic.other => const Color(0xFFE1BEE7),
  };

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: _topicColor(story.topic),
      child: const Center(child: Text('📖', style: TextStyle(fontSize: 36))),
    );
    final n = order;
    return GestureDetector(
      key: Key('story-${story.videoId}'),
      onTap: onTap,
      child: Opacity(
        opacity: dimmed ? 0.35 : 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: n != null ? Border.all(color: NoelColors.gold, width: 4) : null,
                boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      story.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => fallback,
                      frameBuilder: (_, child, frame, sync) => sync || frame != null ? child : fallback,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Text(
                        story.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: NightColors.navy, fontSize: 15, fontWeight: FontWeight.bold, height: 1.2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (n != null)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  key: Key('story-order-${story.videoId}'),
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: NoelColors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Text(
                    '$n',
                    style: const TextStyle(color: NightColors.navy, fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
