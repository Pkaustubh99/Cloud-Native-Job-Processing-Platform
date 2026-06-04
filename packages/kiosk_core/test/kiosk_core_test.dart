import 'package:kiosk_core/kiosk_core.dart';
import 'package:test/test.dart';

void main() {
  test('TestIds active sessions exclude asrm stub', () {
    expect(TestIds.activeForSessions, contains('phq9'));
    expect(TestIds.activeForSessions, isNot(contains('asrm')));
  });

  test('MetricRegistry includes phq9 total duration key', () {
    expect(
      MetricRegistry.keysForTest(TestIds.phq9),
      contains('phq9_totalDurationMs'),
    );
  });

  test('MetricRegistry displayLabel formats keys', () {
    expect(
      MetricRegistry.displayLabel('phq9_item_3_responseTimeMs'),
      'PHQ-9 — Item 3 response time',
    );
    expect(
      MetricRegistry.displayLabel('gad7_totalScore'),
      'GAD-7 — Total score',
    );
  });

  test('MetricRegistry formatValue formats duration and likert', () {
    expect(
      MetricRegistry.formatValue('phq9_totalDurationMs', 2500),
      '2.5 s',
    );
    expect(
      MetricRegistry.formatValue('phq9_item_1_value', 2),
      '2 — More than half the days',
    );
    expect(
      MetricRegistry.formatValue('phq9_severityBand', 'moderately_severe'),
      'Moderately Severe',
    );
  });
}
