import 'package:kiosk_core/kiosk_core.dart';
import 'package:test/test.dart';

void main() {
  test('kiosk session catalog is questionnaires only — no games', () {
    for (final g in TestIds.games) {
      expect(TestIds.activeForSessions.contains(g), isFalse,
          reason: '$g should not be a kiosk session test');
      expect(TestIds.isActive(g), isFalse);
    }
    // Questionnaires stay available.
    expect(TestIds.isActive(TestIds.phq9), isTrue);
    expect(TestIds.isActive(TestIds.gad7), isTrue);
  });

  test('normalization / parsing strip any game ids from a saved list', () {
    expect(
      TestIds.normalizeEnabledTestIds(['phq9', 'memory', 'gad7', 'gonogo']),
      ['phq9', 'gad7'],
    );
    expect(
      TestIds.parseEnabledTestIds(['phq9', 'attention', 'pss']),
      ['phq9', 'pss'],
    );
  });
}
