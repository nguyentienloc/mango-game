import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/coloring.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/content/strokes.dart';

void main() {
  group('shapes', () {
    test('a polygon contains points inside it, not outside', () {
      const tri = PolyShape([TracePoint(0.1, 0.1), TracePoint(0.9, 0.1), TracePoint(0.5, 0.9)]);
      expect(tri.contains(0.5, 0.3), isTrue);
      expect(tri.contains(0.15, 0.8), isFalse);
      expect(tri.contains(0.95, 0.5), isFalse);
    });

    test('an ellipse uses both radii', () {
      const e = EllipseShape(0.5, 0.5, 0.3, 0.1);
      expect(e.contains(0.75, 0.5), isTrue);
      expect(e.contains(0.5, 0.65), isFalse);
    });

    test('a rounded rectangle cuts its corners', () {
      const r = RectShape(0.2, 0.2, 0.4, 0.4, 0.1);
      expect(r.contains(0.4, 0.4), isTrue);
      expect(r.contains(0.21, 0.4), isTrue);
      expect(r.contains(0.205, 0.205), isFalse);
      expect(r.contains(0.7, 0.4), isFalse);
      expect(const RectShape(0.2, 0.2, 0.4, 0.4).contains(0.205, 0.205), isTrue);
    });

    test('a smooth outline passes through its points', () {
      final pts = smoothClosed(const [TracePoint(0.2, 0.2), TracePoint(0.8, 0.2), TracePoint(0.8, 0.8), TracePoint(0.2, 0.8)]);
      expect(pts, hasLength(40));
      expect(pts.first.x, closeTo(0.2, 1e-9));
      expect(pts[10].x, closeTo(0.8, 1e-9));
      expect(PolyShape(pts).contains(0.5, 0.5), isTrue);
    });

    test('shapes parse from JSON', () {
      expect(ColoringShape.fromJson({'ellipse': [0.5, 0.5, 0.1, 0.2]}), isA<EllipseShape>());
      final r = ColoringShape.fromJson({'rect': [0.1, 0.1, 0.2, 0.2, 0.05]}) as RectShape;
      expect(r.radius, 0.05);
      final p = ColoringShape.fromJson({'poly': [[0.1, 0.1], [0.5, 0.1], [0.3, 0.4]], 'smooth': true}) as PolyShape;
      expect(p.points, hasLength(30));
    });
  });

  group('regionAt', () {
    const page = ColoringPage(id: 'p', vi: 'p', en: 'p', regions: [
      ColoringRegion(id: 'body', vi: 'thân', en: 'Body', shapes: [EllipseShape(0.5, 0.6, 0.3, 0.3)]),
      ColoringRegion(id: 'buttons', vi: 'cúc', en: 'Buttons', shapes: [EllipseShape(0.5, 0.5, 0.05, 0.05), EllipseShape(0.5, 0.7, 0.05, 0.05)]),
    ]);

    test('the topmost (last) region wins where regions overlap', () {
      expect(page.regionAt(0.5, 0.5)?.id, 'buttons');
      expect(page.regionAt(0.5, 0.7)?.id, 'buttons');
      expect(page.regionAt(0.3, 0.6)?.id, 'body');
      expect(page.regionAt(0.05, 0.05), isNull);
    });

    test('a tap just outside a small region still finds it', () {
      expect(page.regionAt(0.5, 0.06), isNull);
      expect(page.regionAt(0.18, 0.6, slop: 0.03)?.id, 'body');
      expect(page.regionAt(0.18, 0.6), isNull);
    });
  });

  group('shipped pictures', () {
    late ContentBundle content;

    setUpAll(() async {
      content = await ContentRepository(FileContentSource('content')).load();
    });

    test('ten pictures', () {
      expect(content.coloring.map((p) => p.id), [
        'snowman',
        'christmas_tree',
        'gift',
        'castle',
        'santa',
        'reindeer',
        'cat',
        'flower',
        'house',
        'elsa',
      ]);
    });

    test('every region can be tapped: a good part of it is on top', () {
      const n = 200;
      for (final page in content.coloring) {
        final hits = <String, int>{};
        for (var i = 0; i < n; i++) {
          for (var j = 0; j < n; j++) {
            final r = page.regionAt((i + 0.5) / n, (j + 0.5) / n);
            if (r != null) hits[r.id] = (hits[r.id] ?? 0) + 1;
          }
        }
        for (final r in page.regions) {
          // At least 0.2% of the picture, about 15 x 15 dp on a 344 dp picture.
          expect(hits[r.id] ?? 0, greaterThan(n * n * 0.002), reason: '${page.id}/${r.id}');
        }
      }
    });
  });
}
