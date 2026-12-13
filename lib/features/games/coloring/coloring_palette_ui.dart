import 'dart:ui';

import 'coloring_palette.dart';

export 'coloring_palette.dart';

extension ColoringColorUi on ColoringColor {
  Color get color => Color(argb);
}
