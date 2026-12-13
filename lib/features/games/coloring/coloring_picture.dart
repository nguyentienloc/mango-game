import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/content/coloring.dart';
import 'coloring_palette_ui.dart';

/// How far around a tap that misses every region a region is still looked for (unit box).
const coloringTapSlop = 0.025;

/// While a region glows (Elsa's hint), a tap this close to it (logical pixels) counts as on it.
const coloringHintTapRadius = 24.0;

/// A coloring page drawn square with thick black outlines; [fills] maps region ids to
/// palette colour ids. [onRegionTap] gets the region under a tap (the topmost one).
class ColoringPicture extends StatelessWidget {
  const ColoringPicture({
    super.key,
    required this.page,
    required this.fills,
    this.onRegionTap,
    this.thin = false,
    this.highlight,
  });

  final ColoringPage page;
  final Map<String, String> fills;
  final ValueChanged<ColoringRegion>? onRegionTap;

  /// A region that glows gold: Elsa's request after two misses. A tap within
  /// [coloringHintTapRadius] of it counts as on it.
  final String? highlight;

  /// Thinner outlines for small thumbnails.
  final bool thin;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, c) {
          final side = min(c.maxWidth, c.maxHeight);
          final paint = CustomPaint(
            size: Size.square(side),
            painter: ColoringPainter(page: page, fills: fills, thin: thin, highlight: highlight),
          );
          final onTap = onRegionTap;
          if (onTap == null) return paint;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) {
              final x = d.localPosition.dx / side;
              final y = d.localPosition.dy / side;
              final glow = page.region(highlight ?? '');
              if (glow != null && page.isNear(glow.id, x, y, coloringHintTapRadius / side)) {
                onTap(glow);
                return;
              }
              final r = page.regionAt(x, y, slop: coloringTapSlop);
              if (r != null) onTap(r);
            },
            child: paint,
          );
        },
      ),
    );
  }
}

class ColoringPainter extends CustomPainter {
  const ColoringPainter({required this.page, required this.fills, this.thin = false, this.highlight});

  final ColoringPage page;
  final Map<String, String> fills;
  final bool thin;
  final String? highlight;

  static Path shapePath(ColoringShape shape, double s) => switch (shape) {
        PolyShape(:final points) => Path()..addPolygon([for (final p in points) Offset(p.x * s, p.y * s)], true),
        EllipseShape(:final cx, :final cy, :final rx, :final ry) =>
          Path()..addOval(Rect.fromCenter(center: Offset(cx * s, cy * s), width: 2 * rx * s, height: 2 * ry * s)),
        RectShape(:final x, :final y, :final w, :final h, :final radius) => Path()
          ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * s, y * s, w * s, h * s), Radius.circular(radius * s))),
      };

  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF1B1B1B)
      ..strokeWidth = s * (thin ? 0.012 : 0.014)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..style = PaintingStyle.fill;
    for (final region in page.regions) {
      fill.color = coloringColor(fills[region.id] ?? '')?.color ?? Colors.white;
      for (final shape in region.shapes) {
        final path = shapePath(shape, s);
        canvas
          ..drawPath(path, fill)
          ..drawPath(path, outline);
      }
    }
    final detail = Paint()
      ..style = PaintingStyle.stroke
      ..color = outline.color
      ..strokeWidth = s * (thin ? 0.01 : 0.012)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final line in page.lines) {
      final pts = line.sample(step: 0.01);
      if (pts.length < 2) continue;
      canvas.drawPath(Path()..addPolygon([for (final p in pts) Offset(p.x * s, p.y * s)], false), detail);
    }
    final glow = page.region(highlight ?? '');
    if (glow != null) {
      final halo = Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFFFC940)
        ..strokeWidth = s * 0.03
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      for (final shape in glow.shapes) {
        canvas.drawPath(shapePath(shape, s), halo);
      }
    }
  }

  @override
  bool shouldRepaint(ColoringPainter old) =>
      old.page != page || old.fills != fills || old.thin != thin || old.highlight != highlight;
}
