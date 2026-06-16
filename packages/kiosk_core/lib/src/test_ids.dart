/// Built-in test and game identifiers (ported from MindCheck PWA).
abstract final class TestIds {
  // Questionnaires
  static const ghq12 = 'ghq12';
  static const ghq28 = 'ghq28';
  static const phq9 = 'phq9';
  static const gad7 = 'gad7';
  static const pss = 'pss';
  static const rses = 'rses';
  static const k10 = 'k10';
  static const asrm = 'asrm';

  // Cognitive games
  static const goNoGo = 'gonogo';
  static const attention = 'attention';
  static const memory = 'memory';
  static const counting = 'counting';

  static const questionnaires = [ghq12, ghq28, phq9, gad7, pss, rses, k10, asrm];

  static const games = [goNoGo, attention, memory, counting];

  static const all = [...questionnaires, ...games];

  /// Tests available for physician session configuration (MVP).
  static const activeForSessions = [
    ghq12,
    ghq28,
    phq9,
    gad7,
    pss,
    rses,
    k10,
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
      'ghq-12': ghq12,
      'ghq_12': ghq12,
      'ghq-28': ghq28,
      'ghq_28': ghq28,
      'phq-9': phq9,
      'phq_9': phq9,
      'gad-7': gad7,
      'gad_7': gad7,
      'k-10': k10,
      'k_10': k10,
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

  /// Normalizes dashboard selections before writing to Firestore.
  static List<String> normalizeEnabledTestIds(List<String> ids) {
    final normalized = <String>[];
    for (final id in ids) {
      final canonical = canonicalId(id);
      if (canonical != null &&
          isActive(canonical) &&
          !normalized.contains(canonical)) {
        normalized.add(canonical);
      }
    }
    return normalized;
  }

  /// Reads enabled tests from a physician Firestore document.
  ///
  /// Prefers [enabledTestIds] when that field exists; only falls back to legacy
  /// [enabledTests] when [enabledTestIds] is absent.
  static List<String> enabledTestIdsFromPhysicianData(
    Map<String, dynamic> data,
  ) {
    if (data.containsKey('enabledTestIds')) {
      final raw = data['enabledTestIds'];
      if (raw == null) return [];
      return parseEnabledTestIds(raw);
    }
    if (data.containsKey('enabledTests')) {
      return parseEnabledTestIds(data['enabledTests']);
    }
    return parseEnabledTestIds(null);
  }

  /// Authoritative enabled tests for kiosk sessions (server fetch only).
  ///
  /// Never reads legacy [enabledTests] and never falls back to [activeForSessions].
  static List<String> kioskEnabledTestIdsFromPhysicianData(
    Map<String, dynamic> data,
  ) {
    if (!data.containsKey('enabledTestIds')) {
      throw StateError(
        'Physician profile has no enabledTestIds field. '
        'Open the physician dashboard, choose session tests, and tap Save.',
      );
    }

    final raw = data['enabledTestIds'];
    if (raw == null) {
      throw StateError(
        'Physician enabledTestIds is unset. '
        'Choose at least one test in the physician dashboard and tap Save.',
      );
    }

    if (raw is! List) {
      throw StateError(
        'Physician enabledTestIds must be a Firestore array. '
        'Re-save test settings from the physician dashboard.',
      );
    }

    return parseEnabledTestIds(raw);
  }

  /// - missing/null → defaults for legacy physicians
  /// - explicit list (even empty) → exactly those active tests, no fallback
  static List<String> parseEnabledTestIds(dynamic raw) {
    if (raw == null) {
      return List<String>.from(activeForSessions);
    }

    final parsed = <String>[];

    void addRaw(String value) {
      final id = canonicalId(value);
      if (id != null && isActive(id) && !parsed.contains(id)) {
        parsed.add(id);
      }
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

    return parsed;
  }

  /// Human-readable name for dashboards.
  static String displayName(String id) {
    switch (id) {
      case ghq12:
        return 'GHQ-12';
      case ghq28:
        return 'GHQ-28';
      case phq9:
        return 'PHQ-9';
      case gad7:
        return 'GAD-7';
      case pss:
        return 'PSS';
      case rses:
        return 'RSES';
      case k10:
        return 'K10';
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
