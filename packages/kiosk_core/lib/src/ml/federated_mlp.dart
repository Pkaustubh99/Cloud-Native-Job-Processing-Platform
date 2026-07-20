import 'dart:math' as math;

/// On-device 2-neuron MLP for federated response prediction.
///
/// Architecture (matches the server contract `WEIGHT_LAYOUT`):
///   input[N] -> 2 hidden neurons (ReLU) -> 1 output neuron (sigmoid)
///
/// Flattened weight vector order (same on Kiosk and server):
///   [ W1 row-major (N*2), b1 (2), W2 row-major (2*1), b2 (1) ]
///   length = N*2 + 2 + 2 + 1
///
/// Pure Dart, no dependencies — inference + local training both run on the tablet.
class FederatedMlp {
  FederatedMlp({
    required this.inputDim,
    required this.w1, // [inputDim][2]
    required this.b1, // [2]
    required this.w2, // [2][1]
    required this.b2, // [1]
    required this.featureMean, // [inputDim]
    required this.featureStd, // [inputDim]
  });

  final int inputDim;
  List<List<double>> w1;
  List<double> b1;
  List<List<double>> w2;
  List<double> b2;
  final List<double> featureMean;
  final List<double> featureStd;

  static int weightCountFor(int inputDim) => inputDim * 2 + 2 + 2 + 1;

  /// Build from the server's flattened weight array + feature spec.
  factory FederatedMlp.fromWeights({
    required int inputDim,
    required List<double> weights,
    required List<double> featureMean,
    required List<double> featureStd,
  }) {
    final expected = weightCountFor(inputDim);
    if (weights.length != expected) {
      throw ArgumentError(
        'weight length ${weights.length} != expected $expected for inputDim $inputDim',
      );
    }
    var k = 0;
    final w1 = List.generate(inputDim, (_) => [weights[k++], weights[k++]]);
    final b1 = [weights[k++], weights[k++]];
    final w2 = [
      [weights[k++]],
      [weights[k++]],
    ];
    final b2 = [weights[k++]];
    return FederatedMlp(
      inputDim: inputDim,
      w1: w1,
      b1: b1,
      w2: w2,
      b2: b2,
      featureMean: featureMean,
      featureStd: featureStd,
    );
  }

  /// Flatten back to the server's weight array order.
  List<double> toWeights() {
    final out = <double>[];
    for (final row in w1) {
      out.add(row[0]);
      out.add(row[1]);
    }
    out.addAll(b1);
    out.add(w2[0][0]);
    out.add(w2[1][0]);
    out.addAll(b2);
    return out;
  }

  static double _relu(double z) => z > 0 ? z : 0.0;
  static double _sigmoid(double z) => 1.0 / (1.0 + math.exp(-z));

  /// NaN marks a feature we do not have a measurement for. It standardizes to
  /// 0.0 — the population mean — so an unknown contributes nothing to the
  /// activation.
  ///
  /// This distinction matters clinically: substituting 0 for a missing score
  /// asserts the patient scored zero. With MMSE (mean 25, sd 4) that is -6.25
  /// standard deviations, which saturates the sigmoid and yields a confident
  /// prediction built on a value nobody measured.
  List<double> _standardize(List<double> x) {
    return List.generate(inputDim, (i) {
      if (x[i].isNaN) return 0.0;
      final std = featureStd[i] == 0 ? 1.0 : featureStd[i];
      return (x[i] - featureMean[i]) / std;
    });
  }

  /// Forward pass → probability of response (0..1).
  double predict(List<double> rawFeatures) {
    final x = _standardize(rawFeatures);
    final h = List<double>.filled(2, 0.0);
    for (var j = 0; j < 2; j++) {
      var s = b1[j];
      for (var i = 0; i < inputDim; i++) {
        s += x[i] * w1[i][j];
      }
      h[j] = _relu(s);
    }
    var out = b2[0];
    for (var j = 0; j < 2; j++) {
      out += h[j] * w2[j][0];
    }
    return _sigmoid(out);
  }

  /// One epoch of local gradient descent on this clinic's labeled samples.
  /// samples: list of (rawFeatures, label 0/1). Data stays on the device.
  void trainEpoch(List<(List<double>, int)> samples, {double lr = 0.05}) {
    for (final (raw, y) in samples) {
      final x = _standardize(raw);

      // forward
      final zHidden = List<double>.filled(2, 0.0);
      final h = List<double>.filled(2, 0.0);
      for (var j = 0; j < 2; j++) {
        var s = b1[j];
        for (var i = 0; i < inputDim; i++) {
          s += x[i] * w1[i][j];
        }
        zHidden[j] = s;
        h[j] = _relu(s);
      }
      var zOut = b2[0];
      for (var j = 0; j < 2; j++) {
        zOut += h[j] * w2[j][0];
      }
      final p = _sigmoid(zOut);

      // backprop (binary cross-entropy; dL/dzOut = p - y)
      final dOut = p - y;
      final gradW2 = [h[0] * dOut, h[1] * dOut];
      final gradB2 = dOut;
      final dHidden = List<double>.generate(2, (j) {
        final reluGrad = zHidden[j] > 0 ? 1.0 : 0.0;
        return dOut * w2[j][0] * reluGrad;
      });

      // update output layer
      w2[0][0] -= lr * gradW2[0];
      w2[1][0] -= lr * gradW2[1];
      b2[0] -= lr * gradB2;

      // update hidden layer
      for (var j = 0; j < 2; j++) {
        for (var i = 0; i < inputDim; i++) {
          w1[i][j] -= lr * dHidden[j] * x[i];
        }
        b1[j] -= lr * dHidden[j];
      }
    }
  }

  /// Train several epochs locally, then return the flattened weights to upload.
  List<double> trainLocal(List<(List<double>, int)> samples,
      {int epochs = 50, double lr = 0.05}) {
    for (var e = 0; e < epochs; e++) {
      trainEpoch(samples, lr: lr);
    }
    return toWeights();
  }
}
