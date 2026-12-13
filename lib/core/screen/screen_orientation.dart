import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Which ways the app may turn. Portrait only everywhere, except a story video
/// (watch mode), which may also be turned sideways.
abstract interface class ScreenOrientation {
  Future<void> allow(List<DeviceOrientation> orientations);
}

/// The app's default.
const portraitOnly = [DeviceOrientation.portraitUp];

/// A story video: upright or either way sideways.
const portraitOrLandscape = [
  DeviceOrientation.portraitUp,
  DeviceOrientation.landscapeLeft,
  DeviceOrientation.landscapeRight,
];

class SystemScreenOrientation implements ScreenOrientation {
  const SystemScreenOrientation();

  // A failure only means the screen does not turn; never break the story for it.
  @override
  Future<void> allow(List<DeviceOrientation> orientations) => SystemChrome.setPreferredOrientations(
    orientations,
  ).catchError((Object e) => debugPrint('Setting orientations failed: $e'));
}
