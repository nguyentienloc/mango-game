import 'dart:math';

import '../../../core/coloring/coloring_store.dart';
import '../../../core/content/coloring.dart';
import '../../../core/progress/item_stat.dart';
import 'coloring_palette_ui.dart';

/// ItemStats key whose lastSeen is the last day a finished [pageId] earned a round.
String coloringPaidKey(String pageId) => 'coloring:paid:$pageId';

/// Free colouring: the picture's fills with step-by-step undo (🗑 is a step too).
class FillBoard {
  FillBoard([ColoringFills initial = const {}])
      : _initial = Map.unmodifiable(initial),
        _fills = Map.unmodifiable(initial);

  final ColoringFills _initial;
  ColoringFills _fills;
  final _history = <ColoringFills>[];

  /// Each change makes a new (unmodifiable) map, so a painter can compare by identity.
  ColoringFills get fills => _fills;
  bool get canUndo => _history.isNotEmpty;

  /// True when the picture differs from the one it started from.
  bool get changed => _fills.length != _initial.length || _fills.entries.any((e) => _initial[e.key] != e.value);

  void _set(ColoringFills next) {
    _history.add(_fills);
    _fills = Map.unmodifiable(next);
  }

  /// False when the region already has that colour (nothing to undo).
  bool fill(String regionId, String colorId) {
    if (_fills[regionId] == colorId) return false;
    _set({..._fills, regionId: colorId});
    return true;
  }

  bool clear() {
    if (_fills.isEmpty) return false;
    _set(const {});
    return true;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    _fills = _history.removeLast();
    return true;
  }

  /// Regions given a colour, white included (a white snowman is coloured too).
  int filledCount(ColoringPage page) => page.regions.where((r) => _fills.containsKey(r.id)).length;

  bool isComplete(ColoringPage page) => filledCount(page) == page.regions.length;
}

/// "Tô cái mũ màu đỏ nào!"
class ColoringRequest {
  const ColoringRequest(this.region, this.color);

  final ColoringRegion region;
  final ColoringColor color;
}

enum GuidedTap { correct, wrongRegion, wrongColor, ignored }

/// Elsa never asks for a region showing less than this share of the picture (a nose, a
/// door knob): too small for a small finger.
const guidedMinArea = 0.015;

/// Colouring as Elsa says: [count] requests on one picture, each a different region big
/// enough to tap (fewer when the picture has fewer such regions).
class GuidedRound {
  GuidedRound(this.requests);

  factory GuidedRound.build(ColoringPage page, Random random, {int count = 5}) {
    final areas = page.visibleAreas;
    final regions = [
      for (final r in page.regions)
        if ((areas[r.id] ?? 0) >= guidedMinArea) r,
    ]..shuffle(random);
    final requests = <ColoringRequest>[];
    for (final region in regions.take(count)) {
      final options = [
        for (final c in guidedColors)
          if (requests.isEmpty || c.id != requests.last.color.id) c,
      ];
      requests.add(ColoringRequest(region, options[random.nextInt(options.length)]));
    }
    return GuidedRound(requests);
  }

  final List<ColoringRequest> requests;
  final List<AnswerOutcome> outcomes = [];
  int _index = 0;
  int _wrong = 0;
  bool _answered = false;

  int get index => _index;
  bool get isFinished => _index >= requests.length;
  bool get isLast => _index == requests.length - 1;
  ColoringRequest get current => requests[_index];

  /// After two misses the region to colour glows.
  bool get showHint => _wrong >= 2;
  int get firstTryCount => outcomes.where((o) => o == AnswerOutcome.firstTry).length;

  GuidedTap tap(String regionId, String colorId) {
    if (isFinished || _answered) return GuidedTap.ignored;
    final q = current;
    if (regionId != q.region.id || colorId != q.color.id) {
      _wrong++;
      return regionId != q.region.id ? GuidedTap.wrongRegion : GuidedTap.wrongColor;
    }
    _answered = true;
    outcomes.add(switch (_wrong) {
      0 => AnswerOutcome.firstTry,
      1 => AnswerOutcome.retry,
      _ => AnswerOutcome.hinted,
    });
    return GuidedTap.correct;
  }

  /// Moves to the next request after the praise.
  void next() {
    _index++;
    _wrong = 0;
    _answered = false;
  }
}
