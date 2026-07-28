import 'package:kiosk_core/kiosk_core.dart';
import 'package:test/test.dart';

void main() {
  test('games are selectable for a kiosk session (optional), so isActive', () {
    for (final g in TestIds.games) {
      expect(TestIds.activeForSessions.contains(g), isTrue,
          reason: '$g should be selectable for a kiosk session');
      expect(TestIds.isActive(g), isTrue);
    }
  });

  test('games are OFF by default — the default set is questionnaires only', () {
    for (final g in TestIds.games) {
      expect(TestIds.defaultForSessions.contains(g), isFalse,
          reason: '$g should not be in the default template');
    }
    expect(TestIds.defaultForSessions.contains(TestIds.phq9), isTrue);
    expect(TestIds.defaultForSessions.contains(TestIds.gad7), isTrue);
  });

  test('a saved list keeps questionnaires and any therapist-added games', () {
    // The therapist opted this patient into a memory game alongside PHQ-9.
    expect(
      TestIds.normalizeEnabledTestIds(['phq9', 'memory', 'gad7']),
      ['phq9', 'memory', 'gad7'],
    );
  });

  test('a null/legacy config falls back to questionnaires only', () {
    final ids = TestIds.parseEnabledTestIds(null);
    expect(ids.any(TestIds.isGame), isFalse);
    expect(ids.contains(TestIds.phq9), isTrue);
  });
}
