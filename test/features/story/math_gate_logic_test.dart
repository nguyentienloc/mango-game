import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/features/story/math_gate_logic.dart';

void main() {
  test('answer is the sum', () {
    expect(const MathProblem(3, 5).answer, 8);
  });

  test('2000 random problems are single-digit sums: a, b in 1..9 and a + b <= 9', () {
    for (var seed = 0; seed < 2000; seed++) {
      final p = MathProblem.random(Random(seed));
      expect(p.a, inInclusiveRange(1, 9), reason: 'seed $seed');
      expect(p.b, inInclusiveRange(1, 9), reason: 'seed $seed');
      expect(p.answer, lessThanOrEqualTo(9), reason: 'seed $seed');
      expect('${p.answer}', hasLength(1), reason: 'seed $seed');
    }
  });

  test('every allowed pair shows up and problems vary', () {
    final r = Random(1);
    final seen = {for (var i = 0; i < 2000; i++) MathProblem.random(r)}.map((p) => (p.a, p.b)).toSet();
    // 36 pairs with a, b >= 1 and a + b <= 9.
    expect(seen, hasLength(36));
    final r2 = Random(7);
    expect({for (var i = 0; i < 50; i++) MathProblem.random(r2).answer}.length, greaterThan(4));
  });
}
