import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/coloring.dart';
import 'package:xoai_castle/core/progress/item_stat.dart';
import 'package:xoai_castle/features/games/coloring/coloring_logic.dart';
import 'package:xoai_castle/features/games/coloring/coloring_palette_ui.dart';

ColoringRegion _r(String id) => ColoringRegion(id: id, vi: 'vi $id', en: id, shapes: const [EllipseShape(0.5, 0.5, 0.1, 0.1)]);

final _page = ColoringPage(id: 'p', vi: 'p', en: 'p', regions: [for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g']) _r(id)]);

void main() {
  group('FillBoard', () {
    test('fills, undoes step by step and clears (undoably)', () {
      final board = FillBoard(const {'a': 'red'});
      expect(board.fills, {'a': 'red'});
      expect(board.canUndo, isFalse);
      expect(board.fill('b', 'blue'), isTrue);
      expect(board.fill('a', 'green'), isTrue);
      expect(board.fills, {'a': 'green', 'b': 'blue'});
      expect(board.undo(), isTrue);
      expect(board.fills, {'a': 'red', 'b': 'blue'});
      board.clear();
      expect(board.fills, isEmpty);
      expect(board.undo(), isTrue);
      expect(board.fills, {'a': 'red', 'b': 'blue'});
      expect(board.undo(), isTrue);
      expect(board.fills, {'a': 'red'});
      expect(board.undo(), isFalse);
    });

    test('the same colour again or clearing nothing is not a step', () {
      final board = FillBoard();
      board.fill('a', 'red');
      expect(board.fill('a', 'red'), isFalse);
      board.undo();
      expect(board.clear(), isFalse);
      expect(board.canUndo, isFalse);
    });

    test('each change hands out a new map, so painters repaint', () {
      final board = FillBoard();
      final before = board.fills;
      board.fill('a', 'red');
      expect(identical(before, board.fills), isFalse);
      expect(() => board.fills['x'] = 'y', throwsUnsupportedError);
    });

    test('knows when it differs from the saved picture and when every region is filled', () {
      final board = FillBoard(const {'a': 'red'});
      expect(board.changed, isFalse);
      board.fill('b', 'red');
      expect(board.changed, isTrue);
      board.undo();
      expect(board.changed, isFalse);
      expect(board.filledCount(_page), 1);
      for (final r in _page.regions) {
        board.fill(r.id, 'pink');
      }
      expect(board.isComplete(_page), isTrue);
    });

    test('white counts as empty', () {
      final board = FillBoard();
      board.fill('a', 'white');
      expect(board.filledCount(_page), 0);
    });
  });

  group('GuidedRound', () {
    test('five different regions, never white, never the same colour twice in a row', () {
      for (var seed = 0; seed < 50; seed++) {
        final round = GuidedRound.build(_page, Random(seed));
        expect(round.requests, hasLength(5));
        expect(round.requests.map((q) => q.region.id).toSet(), hasLength(5));
        for (final (i, q) in round.requests.indexed) {
          expect(q.color.id, isNot('white'));
          if (i > 0) expect(q.color.id, isNot(round.requests[i - 1].color.id));
        }
      }
    });

    test('right region and colour is correct; a wrong region or colour asks again', () {
      final round = GuidedRound.build(_page, Random(1));
      final q = round.current;
      final otherRegion = _page.regions.firstWhere((r) => r.id != q.region.id).id;
      final otherColor = guidedColors.firstWhere((c) => c.id != q.color.id).id;
      expect(round.tap(otherRegion, q.color.id), GuidedTap.wrongRegion);
      expect(round.tap(q.region.id, otherColor), GuidedTap.wrongColor);
      expect(round.showHint, isTrue);
      expect(round.tap(q.region.id, q.color.id), GuidedTap.correct);
      expect(round.tap(q.region.id, q.color.id), GuidedTap.ignored);
      expect(round.outcomes, [AnswerOutcome.hinted]);
      round.next();
      expect(round.showHint, isFalse);
      expect(round.tap(round.current.region.id, round.current.color.id), GuidedTap.correct);
      round.next();
      final q3 = round.current;
      expect(round.tap(q3.region.id, guidedColors.firstWhere((c) => c.id != q3.color.id).id), GuidedTap.wrongColor);
      expect(round.tap(q3.region.id, q3.color.id), GuidedTap.correct);
      expect(round.outcomes, [AnswerOutcome.hinted, AnswerOutcome.firstTry, AnswerOutcome.retry]);
      expect(round.firstTryCount, 1);
    });

    test('finishes after the fifth request', () {
      final round = GuidedRound.build(_page, Random(3));
      for (var i = 0; i < 5; i++) {
        expect(round.isLast, i == 4);
        round.tap(round.current.region.id, round.current.color.id);
        round.next();
      }
      expect(round.isFinished, isTrue);
      expect(round.firstTryCount, 5);
      expect(round.tap('a', 'red'), GuidedTap.ignored);
    });
  });
}
