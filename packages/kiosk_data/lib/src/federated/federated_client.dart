import 'dart:convert';
import 'package:http/http.dart' as http;

/// Talks to the federated server (FastAPI). Exchanges ONLY weights — never raw
/// patient data. Endpoints match `depression_pipeline_python/api` .
class FederatedClient {
  FederatedClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  /// e.g. "http://172.30.6.23:8000" (IIT-K server) — no trailing slash.
  final String baseUrl;
  final http.Client _client;

  /// Builds the URL with the layer as a properly encoded query parameter.
  ///
  /// Layer ids contain '+' ("questionnaire+ema"). Interpolating one straight
  /// into a query string sends it raw, and the server decodes '+' as a space —
  /// yielding a 404 for "questionnaire ema". Uri's queryParameters escapes it
  /// to %2B.
  Uri _url(String path, String layer) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: {'layer': layer});

  /// GET /federated/feature-spec?layer=... → feature names, mean/std, weightCount.
  Future<FeatureSpec> fetchFeatureSpec(String layer) async {
    final res = await _client.get(
      _url('/federated/feature-spec', layer),
    );
    _ensureOk(res, 'fetchFeatureSpec');
    return FeatureSpec.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// GET /federated/model?layer=... → the current global weights + version.
  Future<GlobalModel> fetchGlobalModel(String layer) async {
    final res = await _client.get(
      _url('/federated/model', layer),
    );
    _ensureOk(res, 'fetchGlobalModel');
    return GlobalModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// POST /federated/weights → upload this clinic's locally-trained weights.
  Future<int> uploadWeights({
    required String clinicId,
    required String layer,
    required List<double> weights,
    required int sampleCount,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/federated/weights'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clinicId': clinicId,
        'layer': layer,
        'weights': weights,
        'sampleCount': sampleCount,
      }),
    );
    _ensureOk(res, 'uploadWeights');
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return (body['globalVersion'] as num).toInt();
  }

  void _ensureOk(http.Response res, String what) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('$what failed: ${res.statusCode} ${res.body}');
    }
  }

  void close() => _client.close();
}

class FeatureSpec {
  FeatureSpec({
    required this.layer,
    required this.featureNames,
    required this.featureMean,
    required this.featureStd,
    required this.weightCount,
  });

  final String layer;
  final List<String> featureNames;
  final List<double> featureMean;
  final List<double> featureStd;
  final int weightCount;

  int get inputDim => featureNames.length;

  factory FeatureSpec.fromJson(Map<String, dynamic> j) => FeatureSpec(
        layer: j['layer'] as String,
        featureNames:
            (j['featureNames'] as List).map((e) => e as String).toList(),
        featureMean: (j['featureMean'] as List)
            .map((e) => (e as num).toDouble())
            .toList(),
        featureStd: (j['featureStd'] as List)
            .map((e) => (e as num).toDouble())
            .toList(),
        weightCount: (j['weightCount'] as num).toInt(),
      );
}

class GlobalModel {
  GlobalModel({required this.layer, required this.version, required this.weights});

  final String layer;
  final int version;
  final List<double> weights;

  factory GlobalModel.fromJson(Map<String, dynamic> j) => GlobalModel(
        layer: j['layer'] as String,
        version: (j['version'] as num).toInt(),
        weights:
            (j['weights'] as List).map((e) => (e as num).toDouble()).toList(),
      );
}
