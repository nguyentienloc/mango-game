import 'package:flutter/widgets.dart';

enum StoryPlayerState { loading, playing, paused, ended, error }

/// A player for the story screen: [YoutubeStoryPlayer] for video, the audio
/// player for listen only; tests use a fake (widget tests cannot run a WebView).
/// The story screen keeps one for a whole queue and calls [load] again for the
/// next story (after `ended`, or to skip one); after `error` it makes a new one.
abstract interface class StoryPlayerController {
  /// Distinct states as they change; `error` covers blocked embeds and a load that never finishes.
  Stream<StoryPlayerState> get states;

  /// Playback position updates while a video is loaded.
  Stream<Duration> get positions;

  /// The video length; null until the player knows it.
  Future<Duration?> duration();

  /// Loads [videoId] and starts playing it.
  Future<void> load(String videoId);

  Future<void> play();

  Future<void> pause();

  /// 0..100.
  Future<void> setVolume(int percent);

  /// The video surface. The story screen wraps it in IgnorePointer and a touch shield;
  /// with `controls: true` (the parent's preview) it takes touches.
  Widget buildView();

  void dispose();
}

/// Makes a player. With [audioOnly] (listen only) it is the audio player, which
/// plays on with the screen off and shows nothing; otherwise the YouTube view
/// ([controls] lets the parent's preview take touches).
typedef StoryPlayerFactory = StoryPlayerController Function({required bool controls, required bool audioOnly});
