import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/player/domain/steady_quality.dart';

void main() {
  final t0 = DateTime(2026);
  DateTime at(int s) => t0.add(Duration(seconds: s));

  test('given up at the third stall in two minutes, once', () {
    final q = SteadyQuality();
    bool stall(int s) {
      final gaveUp = q.sample(stalled: true, now: at(s));
      q.sample(stalled: false, now: at(s + 1));
      return gaveUp;
    }

    expect(stall(0), isFalse);
    expect(stall(30), isFalse);
    expect(q.steady, isTrue);
    expect(stall(60), isTrue);
    expect(q.steady, isFalse);
    expect(stall(61), isFalse);
    q.reset();
    expect(q.steady, isTrue);
  });

  test('not for stalls far apart, nor one long one', () {
    final q = SteadyQuality();
    for (final s in [0, 130, 260, 390]) {
      expect(q.sample(stalled: true, now: at(s)), isFalse);
      expect(q.sample(stalled: true, now: at(s + 5)), isFalse);
      q.sample(stalled: false, now: at(s + 10));
    }
    expect(q.steady, isTrue);
  });
}
