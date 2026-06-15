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

  test('TestIds.parseEnabledTestIds falls back when list is empty', () {
    expect(TestIds.parseEnabledTestIds([]), contains(TestIds.phq9));
    expect(TestIds.parseEnabledTestIds(null), contains(TestIds.phq9));
  });

  test('TestIds.parseEnabledTestIds normalizes aliases and whitespace', () {
    expect(
      TestIds.parseEnabledTestIds([' PHQ-9 ', 'gad7']),
      orderedEquals([TestIds.phq9, TestIds.gad7]),
    );
  });

  test('Participant.label uses displayName when set', () {
    const withName = Participant(
      id: 'P-001',
      clientId: 'c1',
      displayName: 'Alex',
    );
    expect(withName.label, 'Alex');

    const idOnly = Participant(id: 'P-002', clientId: 'c1');
    expect(idOnly.label, 'P-002');
  });

  test('Physician.fromMap reads enabledTests alias field', () {
    final physician = Physician.fromMap('p1', {
      'clientId': 'c1',
      'enabledTests': ['phq9', 'gad7'],
    });
    expect(physician.enabledTestIds, orderedEquals([TestIds.phq9, TestIds.gad7]));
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
