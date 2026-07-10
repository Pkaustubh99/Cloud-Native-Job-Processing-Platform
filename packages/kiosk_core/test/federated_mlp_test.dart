import 'dart:math';
import 'package:test/test.dart';
import 'package:kiosk_core/kiosk_core.dart';

void main() {
  const n = 20; // questionnaire+ema
  final mean = List<double>.filled(n, 0.0);
  final std = List<double>.filled(n, 1.0);

  test('weightCountFor(20) == 45', () {
    expect(FederatedMlp.weightCountFor(n), 45);
  });

  test('fromWeights -> toWeights round-trips exactly', () {
    final rng = Random(0);
    final w = List<double>.generate(45, (_) => rng.nextDouble() - 0.5);
    final m = FederatedMlp.fromWeights(
        inputDim: n, weights: w, featureMean: mean, featureStd: std);
    final back = m.toWeights();
    expect(back.length, 45);
    for (var i = 0; i < 45; i++) {
      expect(back[i], closeTo(w[i], 1e-12));
    }
  });

  test('predict returns a valid probability in [0,1]', () {
    final w = List<double>.filled(45, 0.1);
    final m = FederatedMlp.fromWeights(
        inputDim: n, weights: w, featureMean: mean, featureStd: std);
    final p = m.predict(List<double>.filled(n, 1.0));
    expect(p, inInclusiveRange(0.0, 1.0));
  });

  test('local training separates two classes (loss drops, acc high)', () {
    final rng = Random(1);
    // responders drawn near +1, non-responders near -1
    List<double> patient(int label) =>
        List<double>.generate(n, (_) => (label == 1 ? 1.0 : -1.0) + rng.nextDouble() * 0.6 - 0.3);
    final samples = <(List<double>, int)>[];
    for (var i = 0; i < 30; i++) {
      final y = rng.nextInt(2);
      samples.add((patient(y), y));
    }

    final w = List<double>.generate(45, (_) => rng.nextDouble() * 0.02 - 0.01);
    final m = FederatedMlp.fromWeights(
        inputDim: n, weights: w, featureMean: mean, featureStd: std);

    double bce() {
      var s = 0.0;
      for (final (x, y) in samples) {
        final p = m.predict(x).clamp(1e-9, 1 - 1e-9);
        s += -(y * log(p) + (1 - y) * log(1 - p));
      }
      return s / samples.length;
    }

    final before = bce();
    final trained = m.trainLocal(samples, epochs: 60);
    final after = bce();

    // weights stay uploadable
    expect(trained.length, 45);
    // training reduced the loss
    expect(after, lessThan(before));

    final acc = samples
            .where((s) => (m.predict(s.$1) >= 0.5) == (s.$2 == 1))
            .length /
        samples.length;
    expect(acc, greaterThan(0.8));
  });
}
