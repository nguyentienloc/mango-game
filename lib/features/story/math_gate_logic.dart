import 'dart:math';

/// The sum a grown-up solves before story time: one digit each and a one-digit
/// answer, so one key press answers it.
class MathProblem {
  const MathProblem(this.a, this.b);

  /// a, b in 1..9 with a + b <= 9 (each of the 36 pairs equally likely).
  static MathProblem random(Random r) {
    while (true) {
      final a = 1 + r.nextInt(9);
      final b = 1 + r.nextInt(9);
      if (a + b <= 9) return MathProblem(a, b);
    }
  }

  final int a, b;

  int get answer => a + b;
}
