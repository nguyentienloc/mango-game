import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Keeps the app alive while a story plays on with the screen off: on Android a
/// small foreground service (type mediaPlayback) with a quiet "telling a story"
/// notification and a partial wake lock (see BackgroundPlaybackService.kt).
abstract interface class BackgroundPlayback {
  /// Starts the service (or updates its notification to [title]).
  Future<void> start({required String title});

  Future<void> stop();

  /// Asks for the notification permission (Android 13+). True when granted or
  /// not needed. A refusal is fine: the story still plays, only without the notification.
  Future<bool> requestNotificationPermission();
}

/// [BackgroundPlayback] over the `xoai/background_playback` method channel
/// (MainActivity.kt). Failures are only logged: background play is a bonus and
/// must never break the story.
class MethodChannelBackgroundPlayback implements BackgroundPlayback {
  const MethodChannelBackgroundPlayback();

  static const channel = MethodChannel('xoai/background_playback');

  @override
  Future<void> start({required String title}) async {
    try {
      await channel.invokeMethod<bool>('start', {'title': title});
    } catch (e) {
      debugPrint('Background playback start failed: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await channel.invokeMethod<void>('stop');
    } catch (e) {
      debugPrint('Background playback stop failed: $e');
    }
  }

  @override
  Future<bool> requestNotificationPermission() async {
    try {
      return await channel.invokeMethod<bool>('requestNotificationPermission') ?? false;
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }
}
