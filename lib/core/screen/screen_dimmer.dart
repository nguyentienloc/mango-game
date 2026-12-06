/// Turns the app's screen brightness down while a story is only listened to,
/// and gives the system brightness back afterwards.
abstract interface class ScreenDimmer {
  /// Very low brightness for this app only.
  Future<void> dim();

  /// Back to the system brightness.
  Future<void> restore();
}

/// Does nothing: the default until the real (screen_brightness) one is wired in.
class NoopScreenDimmer implements ScreenDimmer {
  const NoopScreenDimmer();

  @override
  Future<void> dim() async {}

  @override
  Future<void> restore() async {}
}
