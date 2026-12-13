import 'dart:ui';

import '../../../core/content/coloring.dart';

/// One crayon of the palette; [id] is what a saved picture stores.
class ColoringColor {
  const ColoringColor(this.id, this.vi, this.en, this.color);

  final String id;

  /// Said as "Màu {vi}" / "{en}!" and inside Elsa's requests ("màu {vi}").
  final String vi;
  final String en;
  final Color color;
}

/// The ten big crayons, in palette order.
const coloringPalette = [
  ColoringColor('red', 'đỏ', 'Red', Color(0xFFE53935)),
  ColoringColor('orange', 'cam', 'Orange', Color(0xFFFB8C00)),
  ColoringColor('yellow', 'vàng', 'Yellow', Color(0xFFFFD600)),
  ColoringColor('green', 'xanh lá', 'Green', Color(0xFF43A047)),
  ColoringColor('blue', 'xanh dương', 'Blue', Color(0xFF1E88E5)),
  ColoringColor('purple', 'tím', 'Purple', Color(0xFF8E24AA)),
  ColoringColor('pink', 'hồng', 'Pink', Color(0xFFF48FB1)),
  ColoringColor('brown', 'nâu', 'Brown', Color(0xFF8D6E63)),
  ColoringColor('black', 'đen', 'Black', Color(0xFF263238)),
  ColoringColor('white', 'trắng', 'White', Color(0xFFFFFFFF)),
];

/// Colours Elsa asks for: white looks the same as an empty region, so never white.
final guidedColors = [for (final c in coloringPalette) if (c.id != 'white') c];

ColoringColor? coloringColor(String id) => coloringPalette.where((c) => c.id == id).firstOrNull;

/// Vars of `coloring_color`: "Màu đỏ" – "Red!".
Map<String, String> coloringColorVars(ColoringColor c) => {'color_vi': c.vi, 'color_en': c.en};

/// Vars of `coloring_ask`: "Tô" · "cái mũ" · "màu" · "đỏ" · "nào!".
Map<String, String> coloringAskVars(ColoringRegion r, ColoringColor c) => {'region_vi': r.vi, 'color_vi': c.vi};

/// Vars of `coloring_right`: "Đúng rồi!" · "Hat!".
Map<String, String> coloringRightVars(ColoringRegion r) => {'region_en': r.en};
