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

  /// Maps Firestore / manual entry values to a canonical test id.
  static String? canonicalId(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    for (final id in all) {
      if (normalized == id) return id;
    }

    const aliases = <String, String>{
      'phq-9': phq9,
      'phq_9': phq9,
      'gad-7': gad7,
      'gad_7': gad7,
      'go-no-go': goNoGo,
      'go_nogo': goNoGo,
      'go-no go': goNoGo,
      'spatial span': attention,
      'spatialspan': attention,
      'digit span': memory,
      'digitspan': memory,
      'counting game': counting,
    };
    return aliases[normalized];
  }

  /// Parses physician `enabledTestIds` from Firestore (array, CSV string, etc.).
  static List<String> parseEnabledTestIds(dynamic raw) {
    final parsed = <String>[];

    void addRaw(String value) {
      final id = canonicalId(value);
      if (id != null && !parsed.contains(id)) {
        parsed.add(id);
      }
    }

    if (raw == null) {
      return List<String>.from(activeForSessions);
    }
    if (raw is String) {
      for (final part in raw.split(',')) {
        addRaw(part);
      }
    } else if (raw is List) {
      for (final item in raw) {
        addRaw(item.toString());
      }
    } else if (raw is Map) {
      for (final value in raw.values) {
        addRaw(value.toString());
      }
    }

    if (parsed.isEmpty) {
      return List<String>.from(activeForSessions);
    }
    return parsed;
  }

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
