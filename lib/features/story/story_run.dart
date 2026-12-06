import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';

import 'story_library.dart';
import 'story_models.dart';
import 'story_session.dart';

/// One story-time sitting: owns the [StorySession] and its clock.
///
/// A [Timer] ticks every second. While the clock runs, each tick advances the
/// session by the real time elapsed since the last tick (a monotonic stopwatch,
/// so a late timer loses nothing) — counting toward the current story only while
/// [isPlaying] — and notifies listeners. The clock runs while the app is in the
/// foreground (resumed or merely inactive). In the background (paused, hidden,
/// detached) it stands still, unless the setup is listen only (the audio player
/// plays on with the screen off) and the story [isPlaying] or [isLoading]
/// (buffering counts like playing for the limits). No frames are needed: the screens' limit checks run from these ticks.
///
/// Away from the app [storyBackgroundExpiry] or more (wall clock, counted only
/// while the clock stands in the background) the sitting has [expired]: noticed
/// by the tick while still in the background, or on coming back. The grid
/// screen owns and disposes it.
class StoryRun extends ChangeNotifier with WidgetsBindingObserver {
  StoryRun({required this.setup, required this.library, DateTime Function()? now, Stopwatch? stopwatch})
    : session = StorySession(setup.limit),
      _now = now ?? clock.now,
      _watch = stopwatch ?? (clock.stopwatch()..start()) {
    _foreground = _isForeground(WidgetsBinding.instance.lifecycleState);
    _lastTick = _watch.elapsed;
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(tick, (_) => _onTick());
  }

  static const tick = Duration(seconds: 1);

  final StorySetup setup;
  final StoryLibrary library;
  final StorySession session;

  bool _isPlaying = false;
  bool _isLoading = false;

  /// Whether the current story's video is really playing (set by the player screen).
  bool get isPlaying => _isPlaying;

  set isPlaying(bool playing) => _change(() => _isPlaying = playing);

  /// Whether the current story's video is loading or buffering (not paused by
  /// anyone; set by the player screen).
  bool get isLoading => _isLoading;

  set isLoading(bool loading) => _change(() {
    _isLoading = loading;
    if (!loading) _loadingInBackground = Duration.zero;
  });

  Duration _loadingInBackground = Duration.zero;

  /// How long the story has been loading/buffering in the background with the
  /// clock running; zero once it plays, stops loading or the app is in front.
  Duration get loadingInBackground => _loadingInBackground;

  /// [Story.id]s that failed to play in this sitting; hidden from the grid.
  final Set<String> failedThisRun = {};

  final DateTime Function() _now;
  final Stopwatch _watch;

  /// Stopwatch reading at the last tick (or when the clock last started).
  late Duration _lastTick;

  /// Since when the clock has stood in the background; null while it runs.
  DateTime? _awaySince;
  bool _expired = false;

  /// The app was away for [storyBackgroundExpiry] or more: the sitting is over.
  bool get expired => _expired;

  late final Timer _timer;
  late bool _foreground;
  bool _disposed = false;

  static bool _isForeground(AppLifecycleState? s) =>
      s == null || s == AppLifecycleState.resumed || s == AppLifecycleState.inactive;

  /// The app is in front (resumed or merely inactive): Elsa may speak.
  static bool get appInForeground => _isForeground(WidgetsBinding.instance.lifecycleState);

  /// Stories the child may start now: visible in the chosen topics, not failed,
  /// and allowed by the session (length vs. time left).
  List<Story> get pickable => [
    for (final s in library.visible(topics: setup.topics))
      if (!failedThisRun.contains(s.id) && session.canPick(s)) s,
  ];

  /// Time to say good night: no story is playing and the limit is reached, the
  /// sitting [expired] or nothing is left.
  bool get shouldEnd => session.current == null && (_expired || session.limitReached || pickable.isEmpty);

  /// The clock runs: the app is in front, or a story plays (or buffers) on in the background.
  bool get _counting => _foreground || (setup.mode == StoryViewMode.listen && (_isPlaying || _isLoading));

  /// Applies a change to what the clock depends on. When the clock starts
  /// again, time it stood still (maybe with no ticks at all) is not counted.
  void _change(void Function() apply) {
    final was = _counting;
    apply();
    if (_counting && !was) _lastTick = _watch.elapsed;
    _syncAway();
  }

  /// Starts the away time when the clock stops in the background; playing on
  /// in the background forgives the time away so far.
  void _syncAway() {
    if (_foreground) return;
    if (_counting) {
      _awaySince = null;
    } else {
      _awaySince ??= _now();
    }
  }

  void _onTick() {
    if (_disposed) return;
    final at = _watch.elapsed;
    final dt = at - _lastTick;
    _lastTick = at;
    if (!_counting) {
      _checkExpiry();
      return;
    }
    if (!_foreground && _isLoading) _loadingInBackground += dt;
    session.advance(dt, playing: _isPlaying);
    notifyListeners();
  }

  /// Marks the sitting [expired] once the clock has stood in the background for
  /// [storyBackgroundExpiry]; also checked on coming back.
  void _checkExpiry() {
    final since = _awaySince;
    if (since == null || _expired || _now().difference(since) < storyBackgroundExpiry) return;
    _expired = true;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    _change(() => _foreground = _isForeground(state));
    if (!_foreground) return;
    _loadingInBackground = Duration.zero;
    _checkExpiry();
    _awaySince = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
