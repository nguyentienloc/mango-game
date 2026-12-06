import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The notification permission (Android 13+), asked before listen-only stories
/// start so their media notification can show. A refusal is fine: the story
/// still plays, only without the notification.
abstract interface class NotificationPermission {
  /// True when granted or not needed.
  Future<bool> request();
}

/// Asks over the app's `xoai/background_playback` channel (MainActivity.kt).
/// Any failure (no handler, not Android) is only logged and answers false.
class MethodChannelNotificationPermission implements NotificationPermission {
  const MethodChannelNotificationPermission();

  static const channel = MethodChannel('xoai/background_playback');

  @override
  Future<bool> request() async {
    try {
      return await channel.invokeMethod<bool>('requestNotificationPermission') ?? false;
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }
}
