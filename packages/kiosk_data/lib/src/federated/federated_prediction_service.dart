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
    return DashboardPrediction(
      probabilityOfResponse: probability,
      layerUsed: layer,
      modelVersion: global.version,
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

/// The ML portion of the doctor dashboard (the rest is rendered from raw data).
class DashboardPrediction {
  DashboardPrediction({
    required this.probabilityOfResponse,
    required this.layerUsed,
    required this.modelVersion,
  });

  final double probabilityOfResponse;
  final String layerUsed;
  final int modelVersion;

  String get confidenceLevel {
    final d = (probabilityOfResponse - 0.5).abs();
    if (d >= 0.30) return 'high';
    if (d >= 0.15) return 'medium';
    return 'low';
  }

  int get percent => (probabilityOfResponse * 100).round();
}
