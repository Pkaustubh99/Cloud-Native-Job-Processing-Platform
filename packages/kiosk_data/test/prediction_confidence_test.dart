import 'package:kiosk_data/kiosk_data.dart';
import 'package:test/test.dart';

void main() {
  DashboardPrediction p(double prob, double measured) => DashboardPrediction(
        probabilityOfResponse: prob,
        layerUsed: 'questionnaire+ema',
        modelVersion: 1,
        measuredFraction: measured,
      );

  test('extreme estimate on complete data is high confidence', () {
    expect(p(0.90, 1.0).confidenceLevel, 'high');
  });

  test('extreme estimate is capped when inputs are patchy', () {
    // The abhishek case: decisive-looking number, several unmeasured scores.
    expect(p(0.90, 0.75).confidenceLevel, 'medium');
  });

  test('mostly-unmeasured inputs are never better than low', () {
    expect(p(0.99, 0.40).confidenceLevel, 'low');
    expect(p(0.01, 0.40).confidenceLevel, 'low');
  });

  test('borderline estimate stays low even on complete data', () {
    expect(p(0.52, 1.0).confidenceLevel, 'low');
  });

  group('zero-weighted inputs are reported as collected-but-unused', () {
    DashboardPrediction withIgnored(List<String> ignored) =>
        DashboardPrediction(
          probabilityOfResponse: 0.9,
          layerUsed: 'questionnaire+ema',
          modelVersion: 1,
          ignoredFeatures: ignored,
        );

    test('flags MindCheck as ignored while its weights are zero', () {
      expect(
        withIgnored(['ema_mood_avg', 'games_memory_span']).mindCheckIgnored,
        isTrue,
      );
    });

    test('clears once a clinic contributes MindCheck weights', () {
      expect(withIgnored(const []).mindCheckIgnored, isFalse);
    });

    test('a zero-weighted questionnaire field alone does not flag MindCheck',
        () {
      expect(withIgnored(['days_since_v1']).mindCheckIgnored, isFalse);
    });
  });
}
