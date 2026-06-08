/// Built-in test and game identifiers (ported from MindCheck PWA).
abstract final class TestIds {
  // Questionnaires
  static const phq9 = 'phq9';
  static const gad7 = 'gad7';
  static const pss = 'pss';
  static const rses = 'rses';
  static const asrm = 'asrm';

  // Cognitive games
  static const goNoGo = 'gonogo';
  static const attention = 'attention';
  static const memory = 'memory';
  static const counting = 'counting';

  static const questionnaires = [phq9, gad7, pss, rses, asrm];

  static const games = [goNoGo, attention, memory, counting];

  static const all = [...questionnaires, ...games];

  /// Tests available for physician session configuration (MVP).
  static const activeForSessions = [
    phq9,
    gad7,
    pss,
    rses,
    goNoGo,
    attention,
    memory,
    counting,
  ];

  static bool isActive(String id) => activeForSessions.contains(id);

  static bool isGame(String id) => games.contains(id);

  /// Human-readable name for dashboards.
  static String displayName(String id) {
    switch (id) {
      case phq9:
        return 'PHQ-9';
      case gad7:
        return 'GAD-7';
      case pss:
        return 'PSS';
      case rses:
        return 'RSES';
      case asrm:
        return 'ASRM';
      case goNoGo:
        return 'Focus Game (Go/No-Go)';
      case attention:
        return 'Spatial Span';
      case memory:
        return 'Digit Span';
      case counting:
        return 'Counting Game';
      default:
        return id.toUpperCase();
    }
  }
}
