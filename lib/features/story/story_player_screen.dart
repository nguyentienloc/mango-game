import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/animation_flags.dart';
import '../../app/providers.dart';
import '../../core/playback/background_playback.dart';
import '../../core/screen/screen_awake.dart';
import '../../shared/big_button.dart';
import '../../shared/character_view.dart';
import 'night_sky.dart';
import 'story_models.dart';
import 'story_player.dart';
import 'story_run.dart';

/// Plays one story. The grid has already started it in the session; this screen
/// ends it (finished, left, failed or cut by the time limit) and pops back to the grid.
///
/// The video never takes touches: it sits under IgnorePointer and a transparent
/// shield. In listen mode an opaque night sky with Elsa covers it.
///
/// With [StorySetup.backgroundPlay] the story plays on when the screen goes off
/// or the app goes to the background: no pause on hide, the player page is told
/// it stays visible, and a foreground service ([BackgroundPlayback]) runs from
/// the moment the screen opens until the story is paused, ends or is left. It is
/// started while the app is still in front (Android 12+ does not let an app in
/// the background start one) and kept through loading/buffering — the session
/// clock runs through buffering in the background too — but a story stuck
/// loading for [backgroundStallCap] in the background is paused and the service
/// stopped (then the 10-minute expiry applies). All limits are
/// checked from the session clock's timer ticks and the fade uses timers, so
/// they work without frames (none run in the background); a story ended in the
/// background pops back to the grid, which shows the end screen once back in front.
class StoryPlayerScreen extends ConsumerStatefulWidget {
  const StoryPlayerScreen({super.key, required this.run, required this.story});

  final StoryRun run;
  final Story story;

  /// How long Elsa may take to say the story failed before we go back anyway.
  static const errorSayCap = Duration(seconds: 5);

  static const fadeSteps = 10;

  /// Time + finish: a story paused this long after the time is up ends the session.
  static const pausedAfterLimitCap = Duration(seconds: 30);

  /// Background play: a story stuck loading/buffering in the background this
  /// long is paused and the foreground service stopped (no wake lock for nothing).
  static const backgroundStallCap = Duration(minutes: 2);

  @override
  ConsumerState<StoryPlayerScreen> createState() => _StoryPlayerScreenState();
}

class _StoryPlayerScreenState extends ConsumerState<StoryPlayerScreen> {
  late final StoryPlayerController _player;
  late final ScreenAwake _awake;
  late final BackgroundPlayback _background;
  late final StreamSubscription<StoryPlayerState> _sub;
  late final StreamSubscription<Duration> _positionSub;
  late final AppLifecycleListener _lifecycle;

  /// The app-wide snow holds still while the video plays.
  late final ValueNotifier<bool> _snowPaused;
  StoryPlayerState _state = StoryPlayerState.loading;
  Duration _position = Duration.zero;
  Duration? _duration;

  /// The app is in the background: nothing may play.
  bool _hidden = false;

  /// Foreground time the story has stood paused since the time limit was reached.
  Duration _pausedAfterLimit = Duration.zero;

  /// Set once this screen has ended the story; every later exit path is ignored.
  bool _leaving = false;

  /// The foreground service was asked to run (and not to stop since).
  bool _serviceOn = false;

  /// Paused after loading too long in the background, until ▶ or it plays.
  bool _stalled = false;

  StoryRun get _run => widget.run;

  bool get _backgroundPlay => _run.setup.backgroundPlay;

  @override
  void initState() {
    super.initState();
    _player = ref.read(storyPlayerFactoryProvider)(controls: false, backgroundPlay: _backgroundPlay);
    _awake = ref.read(screenAwakeProvider);
    _background = ref.read(backgroundPlaybackProvider);
    _snowPaused = ref.read(snowfallPausedProvider);
    unawaited(_awake.enable());
    _duration = widget.story.duration;
    _sub = _player.states.listen(_onState);
    _positionSub = _player.positions.listen((p) {
      if (mounted && !_leaving) setState(() => _position = p);
    });
    _run.addListener(_onTick);
    // In the background the video pauses (back in front it waits for ▶), unless
    // it may play on. (The engine always passes through `hidden` on the way to `paused`.)
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hidden = true;
        if (!_leaving && !_backgroundPlay) unawaited(_player.pause());
      },
      onShow: () => _hidden = false,
    );
    _run.isLoading = true;
    _syncService();
    unawaited(_start());
  }

  Future<void> _start() async {
    await _player.load(widget.story.videoId);
    // YouTube remembers the volume between embeds; a faded-out story must not leave the next one silent.
    if (!_leaving) await _player.setVolume(100);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_sub.cancel());
    unawaited(_positionSub.cancel());
    _run.removeListener(_onTick);
    // Only if the route went away without us ending the story. Otherwise the
    // grid may already have started the next story (and its wakelock) during
    // our pop animation, so neither may be touched here.
    if (!_leaving) {
      _setPlaying(false);
      if (identical(_run.session.current, widget.story)) _run.session.finishStory(completed: false);
      unawaited(_awake.disable());
    }
    _leaving = true;
    _syncService();
    _player.dispose();
    super.dispose();
  }

  /// Whether the video plays (or loads/buffers): for the session clock, and the
  /// snow stops while it plays.
  void _setPlaying(bool playing, {bool loading = false}) {
    _run.isPlaying = playing;
    _run.isLoading = loading;
    _snowPaused.value = playing;
  }

  /// Runs the foreground service while background play is on and the story is
  /// loading or playing; stops it once paused, ended or left. Never touched
  /// after this screen has ended the story.
  void _syncService() {
    final want =
        _backgroundPlay &&
        !_leaving &&
        !_stalled &&
        (_state == StoryPlayerState.loading || _state == StoryPlayerState.playing);
    if (want == _serviceOn) return;
    _serviceOn = want;
    unawaited(want ? _background.start(title: widget.story.title) : _background.stop());
  }

  void _onState(StoryPlayerState s) {
    if (_leaving || !mounted) return;
    if (s == StoryPlayerState.playing && _hidden && !_backgroundPlay) {
      // Started (e.g. finished loading) while the app is in the background.
      unawaited(_player.pause());
      return;
    }
    if (s == StoryPlayerState.playing) _stalled = false;
    _setPlaying(s == StoryPlayerState.playing, loading: s == StoryPlayerState.loading && !_stalled);
    if (s == StoryPlayerState.playing && _duration == null) unawaited(_readDuration());
    setState(() => _state = s);
    _syncService();
    switch (s) {
      case StoryPlayerState.ended:
        _leave(completed: true);
      case StoryPlayerState.error:
        unawaited(_fail());
      case StoryPlayerState.loading || StoryPlayerState.playing || StoryPlayerState.paused:
        break;
    }
  }

  Future<void> _readDuration() async {
    final d = await _player.duration();
    if (d != null && mounted) setState(() => _duration = d);
  }

  void _onTick() {
    if (_leaving || !mounted) return;
    final session = _run.session;
    final finishMode = switch (_run.setup.limit) {
      TimeLimit(overrun: StoryOverrun.finish) => true,
      _ => false,
    };
    if (finishMode && session.limitReached && _state == StoryPlayerState.paused) {
      _pausedAfterLimit += StoryRun.tick;
    } else {
      _pausedAfterLimit = Duration.zero;
    }
    if (_run.expired) {
      // Back after a long time away: the sitting is over, no fade.
      unawaited(_stopForTime(fade: false));
    } else if (session.mustStopPlayback || _pausedAfterLimit >= StoryPlayerScreen.pausedAfterLimitCap) {
      unawaited(_stopForTime());
    } else if (!_stalled && _run.loadingInBackground >= StoryPlayerScreen.backgroundStallCap) {
      _stall();
    }
  }

  /// Last thing before popping back to the grid. The wakelock goes off now, not
  /// in dispose: the next story may be picked during our pop animation.
  void _pop() {
    unawaited(_awake.disable());
    if (mounted) Navigator.of(context).pop();
  }

  /// Ends the story and goes back to the grid.
  void _leave({required bool completed}) {
    if (_leaving) return;
    _leaving = true;
    _setPlaying(false);
    _syncService();
    _run.session.finishStory(completed: completed);
    _pop();
  }

  /// 🏠 or the back gesture: back to the grid (the session goes on). The video
  /// stops first so it does not talk over Elsa on the grid.
  void _home() {
    if (_leaving) return;
    unawaited(_player.pause());
    _leave(completed: false);
  }

  Future<void> _fail() async {
    if (_leaving) return;
    _leaving = true;
    _setPlaying(false);
    _syncService();
    _run.session.abandonStory();
    _run.failedThisRun.add(widget.story.id);
    // No new Elsa lines while the app is in the background.
    if (!_hidden) await _sayError();
    _pop();
  }

  Future<void> _sayError() async {
    await ref
        .read(voiceProvider)
        .say('story_error')
        .timeout(StoryPlayerScreen.errorSayCap, onTimeout: () {})
        .catchError((Object e) => debugPrint('Story error voice failed: $e'));
  }

  /// Time is up mid-story (or the sitting [StoryRun.expired]): fade the sound
  /// out over [storyFadeOut] if it is playing and [fade] is set, stop, back to
  /// the grid (which then says good night). Always pauses: a video still
  /// loading or buffering must not start playing on its own afterwards.
  Future<void> _stopForTime({bool fade = true}) async {
    if (_leaving) return;
    _leaving = true;
    if (fade && _state == StoryPlayerState.playing) {
      const steps = StoryPlayerScreen.fadeSteps;
      for (var i = 1; i <= steps; i++) {
        await Future<void>.delayed(storyFadeOut ~/ steps);
        if (!mounted) break;
        await _player.setVolume(100 - i * 100 ~/ steps);
      }
    }
    if (mounted) await _player.pause();
    _setPlaying(false);
    // Only now: the service keeps the app awake through the fade.
    _syncService();
    _run.session.finishStory(completed: fade);
    _pop();
  }

  void _togglePlay() {
    if (_leaving) return;
    if (_state == StoryPlayerState.playing) {
      unawaited(_player.pause());
    } else {
      _stalled = false;
      unawaited(_player.play());
    }
  }

  /// Stuck loading/buffering in the background for [StoryPlayerScreen.backgroundStallCap]:
  /// pause, stop the clock and the service. Back in front ▶ tries again.
  void _stall() {
    _stalled = true;
    unawaited(_player.pause());
    _setPlaying(false);
    _syncService();
  }

  @override
  Widget build(BuildContext context) {
    final listen = _run.setup.mode == StoryViewMode.listen;
    final playing = _state == StoryPlayerState.playing;
    final d = _duration;
    final progress = d == null || d <= Duration.zero
        ? null
        : (_position.inMilliseconds / d.inMilliseconds).clamp(0.0, 1.0);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: IgnorePointer(child: _player.buildView()),
              ),
            ),
            // Touches on the video area do nothing.
            const AbsorbPointer(child: SizedBox.expand()),
            if (listen) _ListenCover(key: const Key('story-listen-cover'), title: widget.story.title),
            if (_state == StoryPlayerState.loading) const Center(child: CircularProgressIndicator(color: Colors.white)),
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (progress != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          // Shows where we are; it cannot be dragged or tapped.
                          child: IgnorePointer(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                key: const Key('story-progress'),
                                value: progress,
                                minHeight: 8,
                                color: NightColors.star,
                                backgroundColor: Colors.white24,
                              ),
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          BigButton(key: const Key('story-home'), emoji: '🏠', size: 64, onTap: _home),
                          const Spacer(),
                          BigButton(
                            key: const Key('story-playpause'),
                            emoji: playing ? '⏸️' : '▶️',
                            size: 88,
                            enabled: !_leaving,
                            onTap: _togglePlay,
                          ),
                          const Spacer(),
                          const SizedBox(width: 64),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Listen mode: the video is hidden under a night sky, Elsa and the story's name.
class _ListenCover extends StatelessWidget {
  const _ListenCover({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return NightSky(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CharacterView(id: 'elsa', size: 160),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: NightColors.text, fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
