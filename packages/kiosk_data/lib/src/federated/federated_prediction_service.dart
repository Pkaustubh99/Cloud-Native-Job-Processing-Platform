import 'package:kiosk_core/kiosk_core.dart';

import 'federated_client.dart';
import 'mindcheck_feature_builder.dart';

/// Ties together the on-device model, the feature builder, and the federated
/// server. This is the single entry point the Kiosk UI calls at a visit.
///
///   • predictForParticipant(...)  → runs inference ON THE DEVICE → dashboard output
///   • contributeLocalTraining(...) → trains locally, uploads WEIGHTS ONLY
///
/// Raw patient data never leaves the device; only weights sync with the server.
class FederatedPredictionService {
  FederatedPredictionService({
    required this.client,
    required this.featureBuilder,
    this.layer = 'questionnaire+ema',
  });

  final FederatedClient client;
  final MindcheckFeatureBuilder featureBuilder;
  final String layer;

  /// Fetch the latest global model + spec, build features on-device, predict.
  Future<DashboardPrediction> predictForParticipant({
    required String participantId,
    required QuestionnaireFeatures questionnaire,
    required int daysSinceV1,
  }) async {
    final spec = await client.fetchFeatureSpec(layer);
    final global = await client.fetchGlobalModel(layer);

    final model = FederatedMlp.fromWeights(
      inputDim: spec.inputDim,
      weights: global.weights,
      featureMean: spec.featureMean,
      featureStd: spec.featureStd,
    );

    final features = await featureBuilder.build(
      participantId: participantId,
      questionnaire: questionnaire,
      daysSinceV1: daysSinceV1,
    );

    final probability = model.predict(features);
    final measured = features.where((f) => !f.isNaN).length;
    return DashboardPrediction(
      probabilityOfResponse: probability,
      layerUsed: layer,
      modelVersion: global.version,
      measuredFraction:
          features.isEmpty ? 0.0 : measured / features.length,
      ignoredFeatures: _zeroWeightedFeatures(global.weights, spec),
    );
  }

  /// Train the tiny model locally on this clinic's labeled samples, then upload
  /// ONLY the weights. `samples` = list of (featureVector, label 0/1).
  Future<int> contributeLocalTraining({
    required String clinicId,
    required List<(List<double>, int)> samples,
    int epochs = 50,
  }) async {
    final spec = await client.fetchFeatureSpec(layer);
    final global = await client.fetchGlobalModel(layer);

    final model = FederatedMlp.fromWeights(
      inputDim: spec.inputDim,
      weights: global.weights,
      featureMean: spec.featureMean,
      featureStd: spec.featureStd,
    );

    final trainedWeights = model.trainLocal(samples, epochs: epochs);

    return client.uploadWeights(
      clinicId: clinicId,
      layer: layer,
      weights: trainedWeights,
      sampleCount: samples.length,
    );
  }
}

/// Inputs whose weights into both hidden neurons are zero, so they cannot move
/// the output whatever their value.
///
/// The warm start was trained on 28 patients who had questionnaire scores but
/// no MindCheck history, so every EMA/journal/game weight is seeded at zero.
/// Those inputs are still collected and stored — that is the point of the
/// current phase — but the dashboard must not imply they informed the estimate.
/// The list empties itself once a clinic contributes trained weights.
///
/// Weight layout: [W1 row-major (N x 2), b1(2), W2(2), b2(1)].
List<String> _zeroWeightedFeatures(
  List<double> weights,
  FeatureSpec spec,
) {
  final ignored = <String>[];
  for (var i = 0; i < spec.featureNames.length; i++) {
    final a = 2 * i, b = 2 * i + 1;
    if (b >= weights.length) break;
    if (weights[a] == 0.0 && weights[b] == 0.0) {
      ignored.add(spec.featureNames[i]);
    }
  }
  return ignored;
}

/// The ML portion of the doctor dashboard (the rest is rendered from raw data).
class DashboardPrediction {
  DashboardPrediction({
    required this.probabilityOfResponse,
    required this.layerUsed,
    required this.modelVersion,
    this.measuredFraction = 1.0,
    this.ignoredFeatures = const [],
  });

  final double probabilityOfResponse;
  final String layerUsed;
  final int modelVersion;

  /// Share of model inputs actually measured for this patient (0..1).
  /// Unmeasured inputs are substituted with the population mean, so a low
  /// value means the estimate rests largely on assumptions.
  final double measuredFraction;

  /// Inputs the current model gives zero weight — collected, but not yet
  /// influencing the estimate.
  final List<String> ignoredFeatures;

  /// True while no MindCheck signal has been learned, i.e. the ema layer is
  /// behaving identically to the questionnaire-only layer.
  bool get mindCheckIgnored =>
      ignoredFeatures.any((f) =>
          f.startsWith('ema_') ||
          f.startsWith('journal_') ||
          f.startsWith('games_'));

  /// Confidence reflects both how decisive the estimate is AND how much of it
  /// was measured.
  ///
  /// Distance from 0.5 alone is extremity, not confidence: a patient with no
  /// clinical scores can produce an extreme number purely from the mean
  /// substitutions, and reporting that as "high" invites a clinician to trust
  /// an estimate nothing was measured for. Completeness therefore caps it.
  String get confidenceLevel {
    final d = (probabilityOfResponse - 0.5).abs();
    final extremity = d >= 0.30
        ? 'high'
        : d >= 0.15
            ? 'medium'
            : 'low';

    if (measuredFraction < 0.5) return 'low';
    if (measuredFraction < 0.8 && extremity == 'high') return 'medium';
    return extremity;
  }

  int get percent => (probabilityOfResponse * 100).round();
}
