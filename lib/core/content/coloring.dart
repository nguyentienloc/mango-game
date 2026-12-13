import 'dart:math';

import 'strokes.dart';

/// A closed outline in the unit box (0..1 both ways, y grows downwards).
sealed class ColoringShape {
  const ColoringShape();

  /// Whether the unit-box point ([x], [y]) is inside the shape.
  bool contains(double x, double y);

  static ColoringShape fromJson(Map<String, dynamic> json) {
    List<double> nums(Object? v) => [for (final n in v as List) (n as num).toDouble()];
    if (json['ellipse'] case final List e) {
      final v = nums(e);
      return EllipseShape(v[0], v[1], v[2], v[3]);
    }
    if (json['rect'] case final List r) {
      final v = nums(r);
      return RectShape(v[0], v[1], v[2], v[3], v.length > 4 ? v[4] : 0);
    }
    final points = [for (final p in json['poly'] as List) TracePoint(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble())];
    return PolyShape(json['smooth'] == true ? smoothClosed(points) : points);
  }
}

/// A polygon; smooth outlines are already sampled into many points.
class PolyShape extends ColoringShape {
  const PolyShape(this.points);

  final List<TracePoint> points;

  @override
  bool contains(double x, double y) {
    // Even-odd ray casting to the right.
    var inside = false;
    for (var i = 0, j = points.length - 1; i < points.length; j = i++) {
      final a = points[i];
      final b = points[j];
      if ((a.y > y) != (b.y > y) && x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x) inside = !inside;
    }
    return inside;
  }
}

class EllipseShape extends ColoringShape {
  const EllipseShape(this.cx, this.cy, this.rx, this.ry);

  final double cx;
  final double cy;
  final double rx;
  final double ry;

  @override
  bool contains(double x, double y) => pow((x - cx) / rx, 2) + pow((y - cy) / ry, 2) <= 1;
}

/// An axis-aligned rectangle with corners rounded by [radius].
class RectShape extends ColoringShape {
  const RectShape(this.x, this.y, this.w, this.h, [this.radius = 0]);

  final double x;
  final double y;
  final double w;
  final double h;
  final double radius;

  @override
  bool contains(double px, double py) {
    if (px < x || px > x + w || py < y || py > y + h) return false;
    final r = min(radius, min(w, h) / 2);
    if (r <= 0) return true;
    // Inside the rectangle: only the four corner squares need the circle test.
    // max() keeps the bounds ordered when rounding puts x + r a hair past x + w - r.
    final cx = px.clamp(x + r, max(x + r, x + w - r));
    final cy = py.clamp(y + r, max(y + r, y + h - r));
    return pow(px - cx, 2) + pow(py - cy, 2) <= r * r;
  }
}

/// A closed Catmull-Rom curve through [points], sampled [perSegment] times per segment.
List<TracePoint> smoothClosed(List<TracePoint> points, {int perSegment = 10}) {
  final n = points.length;
  final out = <TracePoint>[];
  for (var i = 0; i < n; i++) {
    final p0 = points[(i - 1 + n) % n];
    final p1 = points[i];
    final p2 = points[(i + 1) % n];
    final p3 = points[(i + 2) % n];
    for (var k = 0; k < perSegment; k++) {
      final t = k / perSegment;
      final t2 = t * t;
      final t3 = t2 * t;
      double f(double a, double b, double c, double d) =>
          0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3);
      out.add(TracePoint(f(p0.x, p1.x, p2.x, p3.x), f(p0.y, p1.y, p2.y, p3.y)));
    }
  }
  return out;
}

/// A part of a picture that fills with one colour as a whole, e.g. the snowman's hat.
/// It may have several shapes (the three buttons fill together).
class ColoringRegion {
  const ColoringRegion({required this.id, required this.vi, required this.en, required this.shapes});

  factory ColoringRegion.fromJson(Map<String, dynamic> json) => ColoringRegion(
        id: json['id'] as String,
        vi: json['vi'] as String,
        en: json['en'] as String,
        shapes: [for (final s in json['shapes'] as List) ColoringShape.fromJson(s as Map<String, dynamic>)],
      );

  final String id;

  /// How Elsa names it in Vietnamese (`cái mũ`) and English (`Hat`).
  final String vi;
  final String en;
  final List<ColoringShape> shapes;

  bool contains(double x, double y) => shapes.any((s) => s.contains(x, y));
}

/// A picture to colour (packs/coloring.json). Regions are painted in order, so a later
/// region covers an earlier one and wins a tap where they overlap. [lines] are black
/// details drawn on top that can't be filled (a smile, whiskers).
class ColoringPage {
  const ColoringPage({required this.id, required this.vi, required this.en, required this.regions, this.lines = const []});

  factory ColoringPage.fromJson(Map<String, dynamic> json) => ColoringPage(
        id: json['id'] as String,
        vi: json['vi'] as String,
        en: json['en'] as String,
        regions: [for (final r in json['regions'] as List) ColoringRegion.fromJson(r as Map<String, dynamic>)],
        lines: [for (final s in (json['lines'] as List? ?? const [])) Stroke.fromJson(s as List)],
      );

  final String id;
  final String vi;
  final String en;
  final List<ColoringRegion> regions;
  final List<Stroke> lines;

  /// The topmost region under the unit-box point, or null outside the picture. When the
  /// point misses every region, points [slop] away around it are tried, so a small finger
  /// just outside a small region still hits it.
  ColoringRegion? regionAt(double x, double y, {double slop = 0}) {
    ColoringRegion? at(double px, double py) {
      for (final r in regions.reversed) {
        if (r.contains(px, py)) return r;
      }
      return null;
    }

    final hit = at(x, y);
    if (hit != null || slop <= 0) return hit;
    for (var k = 0; k < 8; k++) {
      final a = k * pi / 4;
      final near = at(x + slop * cos(a), y + slop * sin(a));
      if (near != null) return near;
    }
    return null;
  }

  ColoringRegion? region(String id) => regions.where((r) => r.id == id).firstOrNull;

  /// The share of the picture (0..1) where each region is the topmost one, so a region
  /// mostly covered by others counts small. Sampled on a grid once per page.
  Map<String, double> get visibleAreas => _visibleAreas[this] ??= _sampleAreas(100);

  Map<String, double> _sampleAreas(int grid) {
    final hits = {for (final r in regions) r.id: 0};
    for (var i = 0; i < grid; i++) {
      for (var j = 0; j < grid; j++) {
        final r = regionAt((i + 0.5) / grid, (j + 0.5) / grid);
        if (r != null) hits[r.id] = hits[r.id]! + 1;
      }
    }
    return {for (final e in hits.entries) e.key: e.value / (grid * grid)};
  }

  /// Whether a point where [regionId] is the topmost region lies within [radius] of
  /// ([x], [y]) (all in the unit box).
  bool isNear(String regionId, double x, double y, double radius) {
    bool here(double px, double py) => regionAt(px, py)?.id == regionId;
    if (here(x, y)) return true;
    for (var ring = 1; ring <= 4; ring++) {
      final d = radius * ring / 4;
      for (var k = 0; k < 16; k++) {
        final a = k * pi / 8;
        if (here(x + d * cos(a), y + d * sin(a))) return true;
      }
    }
    return false;
  }
}

final _visibleAreas = Expando<Map<String, double>>('coloring visible areas');
