/// Built-in test identifiers. ASRM is stubbed and inactive in MVP.
abstract final class TestIds {
  static const phq9 = 'phq9';
  static const gad7 = 'gad7';
  static const asrm = 'asrm';

  static const all = [phq9, gad7, asrm];

  /// Tests available for physician session configuration (MVP).
  static const activeForSessions = [phq9, gad7];

  static bool isActive(String id) => activeForSessions.contains(id);

  /// Human-readable test name for dashboards.
  static String displayName(String id) {
    switch (id) {
      case phq9:
        return 'PHQ-9';
      case gad7:
        return 'GAD-7';
      case asrm:
        return 'ASRM';
      default:
        return id.toUpperCase();
    }
  }
}
