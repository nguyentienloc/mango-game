import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/animation_flags.dart';
import '../../app/providers.dart';
import '../../core/playback/background_playback.dart';
import '../../core/screen/screen_awake.dart';
import '../../core/screen/screen_dimmer.dart';
import '../../core/screen/screen_orientation.dart';
import '../../shared/big_button.dart';
import '../../shared/character_view.dart';
import 'night_sky.dart';
import 'story_end_screen.dart';
import 'story_models.dart';
import 'story_player.dart';
import 'story_run.dart';

/// Plays the chosen [queue] one story after another, then replaces itself with
/// the end screen (the grid is not seen again).
///
/// Each story is started in the session here and ended here: it ends by itself
/// (counts), ⏭ skips it (counts after [storyCountsAfter] of real play), it fails
/// (never counts; Elsa says so if the app is in front, then the next one), or
/// the time limit cuts it. The next story is the next one in the queue that the
/// session still allows; none left, the limit reached or 🏠 / back → end screen.
/// One player plays the whole queue ([StoryPlayerController.load] again for the
/// next story); a player that failed is replaced by a new one.
///
/// Watch mode: the YouTube view, which never takes touches (IgnorePointer and a
/// transparent shield); the screen stays on, and in the background the video
/// pauses (back in front it waits for ▶). The phone may be turned sideways here
/// (only here: [ScreenOrientation] is set back to portrait only on leaving):
/// sideways the video fills the screen with just a small 🏠 and ⏸/▶ on top,
/// which fade out after [overlayShowFor] and come back on a tap anywhere.
///
/// Listen only: the audio player, which plays on with the screen off or the app
/// in the background (the session clock runs on while it plays or buffers). No
/// wakelock — the screen goes off by itself — and a dark screen: black, Elsa,
/// the title and the progress very faint, no snow, and the app's brightness
/// turned down ([ScreenDimmer]) until the screen is left. A story stuck loading
/// for [backgroundStallCap] in the background is paused (then the 10-minute
/// expiry applies). All limits are checked from the session clock's timer ticks
/// and the fade uses timers, so they work without frames.
class StoryPlayerScreen extends ConsumerStatefulWidget {
  const StoryPlayerScreen({super.key, required this.run, required this.queue});

  final StoryRun run;

  /// The stories to play, in order; at least one.
  final List<Story> queue;

  /// How long Elsa may take to say a story failed before we go on anyway.
  static const errorSayCap = Duration(seconds: 5);

  static const fadeSteps = 10;

  /// Time + finish: a story paused this long after the time is up ends the session.
  static const pausedAfterLimitCap = Duration(seconds: 30);

  /// Listen only: a story stuck loading/buffering in the background this long is paused.
  static const backgroundStallCap = Duration(minutes: 2);

  /// Watch mode sideways: how long 🏠 and ⏸/▶ stay on top of the video after a tap.
  static const overlayShowFor = Duration(seconds: 3);

  @override
  ConsumerState<StoryPlayerScreen> createState() => _StoryPlayerScreenState();
}

class _StoryPlayerScreenState extends ConsumerState<StoryPlayerScreen> {
  late StoryPlayerController _player;
  late ScreenAwake _awake;
  late ScreenDimmer _dimmer;
  late ScreenOrientation _orientation;
  late BackgroundPlayback _background;
  StreamSubscription<StoryPlayerState>? _sub;
  StreamSubscription<Duration>? _positionSub;
  late final AppLifecycleListener _lifecycle;

  /// The app-wide snow holds still while a story plays, and is gone in listen mode.
  late final ValueNotifier<bool> _snowPaused;
  late final ValueNotifier<bool> _snowHidden;

  /// Index in the queue of the story now playing (or failing).
  int _index = 0;
  StoryPlayerState _state = StoryPlayerState.loading;
  Duration _position = Duration.zero;
  Duration? _duration;

  /// The app is in the background.
  bool _hidden = false;

  /// Foreground time the story has stood paused since the time limit was reached.
  Duration _pausedAfterLimit = Duration.zero;

  /// Set once the sitting is ending here; every later path is ignored.
  bool _ended = false;

  /// A story failed; Elsa is saying so before the next one.
  bool _failing = false;

  /// The wakelock / dim / hidden snow were given back.
  bool _released = false;

  /// Paused after loading too long in the background, until ▶ or it plays.
  bool _stalled = false;

  /// Title the foreground service (listen only) was last started with; null while it is off.
  String? _serviceTitle;

  /// Watch mode, phone sideways: the video fills the screen.
  bool _landscape = false;

  /// Sideways: 🏠 and ⏸/▶ are shown on top of the video, until [_overlayTimer] fires.
  bool _overlayShown = true;
  Timer? _overlayTimer;

  StoryRun get _run => widget.run;

  Story get _story => widget.queue[_index];

  bool get _listen => _run.setup.mode == StoryViewMode.listen;

  @override
  void initState() {
    super.initState();
    _awake = ref.read(screenAwakeProvider);
    _dimmer = ref.read(screenDimmerProvider);
    _orientation = ref.read(screenOrientationProvider);
    _background = ref.read(backgroundPlaybackProvider);
    _snowPaused = ref.read(snowfallPausedProvider);
    _snowHidden = ref.read(snowfallHiddenProvider);
    if (_listen) {
      unawaited(_dimmer.dim());
      _snowHidden.value = true;
    } else {
      unawaited(_awake.enable());
      unawaited(_orientation.allow(portraitOrLandscape));
    }
    _attach(_newPlayer());
    _run.addListener(_onTick);
    // In watch mode the video pauses in the background (back in front it waits
    // for ▶). (The engine always passes through `hidden` on the way to `paused`.)
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hidden = true;
        if (!_ended && !_listen) unawaited(_player.pause());
      },
      onShow: () => _hidden = false,
    );
    final first = _nextIndex(-1);
    if (first == null) {
      // Nothing in the queue may start any more (time ran on while picking).
      _run.isLoading = false;
      scheduleMicrotask(_finishSession);
    } else {
      _startStory(first);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final landscape = !_listen && MediaQuery.orientationOf(context) == Orientation.landscape;
    if (landscape == _landscape) return;
    _landscape = landscape;
    // Just turned sideways: the buttons show, then fade.
    if (landscape) {
      _restartOverlayTimer();
    } else {
      _overlayTimer?.cancel();
    }
  }

  /// Shows 🏠 and ⏸/▶ (sideways) for another [StoryPlayerScreen.overlayShowFor].
  void _showOverlay() {
    if (!mounted) return;
    setState(_restartOverlayTimer);
  }

  void _restartOverlayTimer() {
    _overlayShown = true;
    _overlayTimer?.cancel();
    _overlayTimer = Timer(StoryPlayerScreen.overlayShowFor, () {
      if (mounted) setState(() => _overlayShown = false);
    });
  }

  @override
  void dispose() {
    _overlayTimer?.cancel();
    _lifecycle.dispose();
    _detach();
    _run.removeListener(_onTick);
    // Only if the route went away without us ending the sitting.
    if (!_ended) {
      _ended = true;
      _setPlaying(false);
      _run.session.finishStory(completed: false);
      _release();
      _syncService();
    }
    _player.dispose();
    super.dispose();
  }

  StoryPlayerController _newPlayer() => ref.read(storyPlayerFactoryProvider)(controls: false, audioOnly: _listen);

  void _attach(StoryPlayerController player) {
    _player = player;
    _sub = player.states.listen(_onState);
    _positionSub = player.positions.listen((p) {
      if (mounted && !_ended && !_failing) setState(() => _position = p);
    });
  }

  void _detach() {
    unawaited(_sub?.cancel());
    unawaited(_positionSub?.cancel());
    _sub = null;
    _positionSub = null;
  }

  /// A failed player may be stuck: the next story gets a new one.
  void _replacePlayer() {
    _detach();
    _player.dispose();
    _attach(_newPlayer());
  }

  /// The first story after [from] in the queue that the session still allows.
  int? _nextIndex(int from) {
    for (var i = from + 1; i < widget.queue.length; i++) {
      if (_run.session.canPick(widget.queue[i])) return i;
    }
    return null;
  }

  void _startStory(int i) {
    _index = i;
    final story = _story;
    _run.session.startStory(story);
    _duration = story.duration;
    _position = Duration.zero;
    _pausedAfterLimit = Duration.zero;
    _stalled = false;
    _state = StoryPlayerState.loading;
    _setPlaying(false, loading: true);
    if (mounted) setState(() {});
    _syncService();
    unawaited(_load(story));
  }

  Future<void> _load(Story story) async {
    final player = _player;
    await player.load(story.videoId);
    // YouTube remembers the volume between videos; a faded-out story must not leave the next one silent.
    if (!_ended && identical(player, _player) && identical(_run.session.current, story)) await player.setVolume(100);
  }

  /// Whether the story plays (or loads/buffers): for the session clock, and the
  /// snow stops while it plays.
  void _setPlaying(bool playing, {bool loading = false}) {
    _run.isPlaying = playing;
    _run.isLoading = loading;
    _snowPaused.value = playing;
  }

  /// Gives back the wakelock and portrait only (watch) or the brightness and
  /// the snow (listen). Once.
  void _release() {
    if (_released) return;
    _released = true;
    if (_listen) {
      unawaited(_dimmer.restore());
      _snowHidden.value = false;
    } else {
      unawaited(_awake.disable());
      unawaited(_orientation.allow(portraitOnly));
    }
  }

  void _onState(StoryPlayerState s) {
    if (_ended || _failing || !mounted) return;
    if (s == StoryPlayerState.playing && _hidden && !_listen) {
      // Started (e.g. finished loading) while the app is in the background.
      unawaited(_player.pause());
      return;
    }
    if (s == StoryPlayerState.playing) _stalled = false;
    _setPlaying(s == StoryPlayerState.playing, loading: s == StoryPlayerState.loading && !_stalled);
    if (s == StoryPlayerState.playing && _duration == null) unawaited(_readDuration());
    setState(() => _state = s);
    // `ended` / `error` are not synced: the next story (or the end) decides.
    if (s != StoryPlayerState.ended && s != StoryPlayerState.error) _syncService();
    switch (s) {
      case StoryPlayerState.ended:
        _storyDone(completed: true);
      case StoryPlayerState.error:
        unawaited(_fail());
      case StoryPlayerState.loading || StoryPlayerState.playing || StoryPlayerState.paused:
        break;
    }
  }

  Future<void> _readDuration() async {
    final story = _story;
    final d = await _player.duration();
    if (d != null && mounted && identical(_run.session.current, story)) setState(() => _duration = d);
  }

  void _onTick() {
    if (_ended || !mounted) return;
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
    } else if (!_stalled && !_failing && _run.loadingInBackground >= StoryPlayerScreen.backgroundStallCap) {
      _stall();
    }
  }

  /// The story ended by itself or was skipped: on to the next one.
  void _storyDone({required bool completed}) {
    _run.session.finishStory(completed: completed);
    _setPlaying(false);
    _next();
  }

  /// Starts the next story in the queue, or ends the sitting when none is left,
  /// the limit is reached or the sitting expired.
  void _next() {
    final next = _run.expired || _run.session.limitReached ? null : _nextIndex(_index);
    if (next == null) {
      _finishSession();
    } else {
      _startStory(next);
    }
  }

  /// ⏭: the story counts if it played long enough.
  void _skip() {
    if (_ended || _failing) return;
    _storyDone(completed: false);
  }

  /// 🏠 or the back gesture: the sitting is over.
  void _home() {
    if (_ended) return;
    _run.session.finishStory(completed: false);
    _finishSession();
  }

  Future<void> _fail() async {
    _failing = true;
    _setPlaying(false);
    // The service stays on through Elsa's line: the next story (if any) follows at once.
    _run.session.abandonStory();
    _run.failedThisRun.add(_story.id);
    _replacePlayer();
    setState(() {});
    // No new Elsa lines while the app is in the background.
    if (!_hidden) await _sayError();
    _failing = false;
    if (_ended || !mounted) return;
    _next();
  }

  Future<void> _sayError() async {
    await ref
        .read(voiceProvider)
        .say('story_error')
        .timeout(StoryPlayerScreen.errorSayCap, onTimeout: () {})
        .catchError((Object e) => debugPrint('Story error voice failed: $e'));
  }

  /// Ends the sitting: stops the sound (unless [pause] is off: already stopped),
  /// gives back the screen and replaces this screen with the end screen (built
  /// once the app is in front again; Elsa says nothing in the background).
  void _finishSession({bool pause = true}) {
    if (_ended && pause) return;
    _ended = true;
    if (pause && _state != StoryPlayerState.ended) unawaited(_player.pause());
    _setPlaying(false);
    _release();
    _syncService();
    if (!mounted) return;
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const StoryEndScreen(reason: StoryEndReason.finished)),
      ),
    );
  }

  /// Time is up mid-story (or the sitting [StoryRun.expired]): fade the sound
  /// out over [storyFadeOut] if it is playing and [fade] is set, stop, good
  /// night. Always pauses: a story still loading or buffering must not start
  /// playing on its own afterwards.
  Future<void> _stopForTime({bool fade = true}) async {
    if (_ended) return;
    _ended = true;
    if (fade && _state == StoryPlayerState.playing) {
      const steps = StoryPlayerScreen.fadeSteps;
      for (var i = 1; i <= steps; i++) {
        await Future<void>.delayed(storyFadeOut ~/ steps);
        if (!mounted) break;
        await _player.setVolume(100 - i * 100 ~/ steps);
      }
    }
    if (mounted) await _player.pause();
    _run.session.finishStory(completed: fade);
    _finishSession(pause: false);
  }

  void _togglePlay() {
    if (_ended || _failing) return;
    if (_state == StoryPlayerState.playing) {
      unawaited(_player.pause());
    } else {
      _stalled = false;
      unawaited(_player.play());
    }
  }

  /// Stuck loading/buffering in the background for [StoryPlayerScreen.backgroundStallCap]:
  /// pause and stop the clock. Back in front ▶ tries again.
  void _stall() {
    _stalled = true;
    unawaited(_player.pause());
    _setPlaying(false);
    _syncService();
  }

  /// Listen only: the foreground service runs while a story loads or plays, also
  /// across the queue (a new story just updates the title); off on pause, stall,
  /// the end of the sitting or leaving. Watch mode never starts it.
  void _syncService() {
    final want =
        _listen &&
        !_ended &&
        !_stalled &&
        (_failing || _state == StoryPlayerState.loading || _state == StoryPlayerState.playing);
    if (want) {
      final title = _story.title;
      if (_serviceTitle == title) return;
      _serviceTitle = title;
      unawaited(_background.start(title: title));
    } else if (_serviceTitle != null) {
      _serviceTitle = null;
      unawaited(_background.stop());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_landscape) return _buildLandscape();
    final listen = _listen;
    final playing = _state == StoryPlayerState.playing;
    final d = _duration;
    final progress = d == null || d <= Duration.zero
        ? null
        : (_position.inMilliseconds / d.inMilliseconds).clamp(0.0, 1.0);
    final busy = _ended || _failing;
    final controls = Row(
      children: [
        BigButton(key: const Key('story-home'), emoji: '🏠', size: 64, onTap: _home),
        const Spacer(),
        BigButton(
          key: const Key('story-playpause'),
          emoji: playing ? '⏸️' : '▶️',
          size: 88,
          enabled: !busy,
          onTap: _togglePlay,
        ),
        const Spacer(),
        BigButton(key: const Key('story-next'), emoji: '⏭️', size: 64, enabled: !busy, onTap: _skip),
      ],
    );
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
            if (listen) _ListenCover(key: const Key('story-listen-cover'), title: _story.title),
            if (_state == StoryPlayerState.loading)
              Center(child: CircularProgressIndicator(color: listen ? _Dim.content : Colors.white)),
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
                            child: Opacity(
                              opacity: listen ? _Dim.contentOpacity : 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  key: const Key('story-progress'),
                                  value: progress,
                                  minHeight: 8,
                                  color: listen ? _Dim.content : NightColors.star,
                                  backgroundColor: listen ? _Dim.track : Colors.white24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      // Listen only: faint, but still well visible on black.
                      if (listen)
                        Opacity(key: const Key('story-dim-controls'), opacity: _Dim.controlsOpacity, child: controls)
                      else
                        controls,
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

  /// Watch mode sideways: the video on the whole screen, nothing else but a
  /// small 🏠 and ⏸/▶ that fade out and come back on a tap.
  Widget _buildLandscape() {
    final playing = _state == StoryPlayerState.playing;
    final busy = _ended || _failing;
    void togglePlay() {
      _togglePlay();
      _showOverlay();
    }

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
            // Touches on the video only bring the buttons back.
            GestureDetector(
              key: const Key('story-touch-shield'),
              behavior: HitTestBehavior.opaque,
              onTap: _showOverlay,
              child: const SizedBox.expand(),
            ),
            if (_state == StoryPlayerState.loading) const Center(child: CircularProgressIndicator(color: Colors.white)),
            IgnorePointer(
              ignoring: !_overlayShown,
              child: AnimatedOpacity(
                key: const Key('story-landscape-overlay'),
                opacity: _overlayShown ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: SafeArea(
                  child: Stack(
                    children: [
                      Positioned(
                        left: 16,
                        top: 16,
                        child: BigButton(key: const Key('story-home'), emoji: '🏠', size: 56, onTap: _home),
                      ),
                      Center(
                        child: BigButton(
                          key: const Key('story-playpause'),
                          emoji: playing ? '⏸️' : '▶️',
                          size: 72,
                          enabled: !busy,
                          onTap: togglePlay,
                        ),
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

/// The dark listen-only look.
abstract final class _Dim {
  /// Elsa, the title and the progress bar.
  static const contentOpacity = 0.3;

  /// The buttons: white at half strength on black is about 5:1.
  static const controlsOpacity = 0.5;

  /// Dark grey text and bar.
  static const content = Color(0xFF9E9E9E);
  static const track = Color(0xFF424242);
}

/// Listen only: black, with a faint Elsa and the story's name. No stars, no snow.
class _ListenCover extends StatelessWidget {
  const _ListenCover({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 140),
          child: Center(
            child: Opacity(
              opacity: _Dim.contentOpacity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CharacterView(id: 'elsa', size: 140),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _Dim.content, fontSize: 22, fontWeight: FontWeight.bold),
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
