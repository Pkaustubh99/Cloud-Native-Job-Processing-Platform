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
  static const dass21 = 'dass21';
  static const audit = 'audit';
  static const dast10 = 'dast10';
  static const srq20 = 'srq20';
  static const cageAid = 'cageaid';
  static const asrm = 'asrm';

  // Cognitive games
  static const goNoGo = 'gonogo';
  static const attention = 'attention';
  static const memory = 'memory';
  static const digitSpanBack = 'digitspanback';
  static const counting = 'counting';
  static const middleFish = 'middlefish';
  static const twoTap = 'twotap';
  static const luckyDoor = 'luckydoor';

  static const questionnaires = [
    ghq12,
    ghq28,
    phq9,
    gad7,
    pss,
    rses,
    k10,
    dass21,
    audit,
    dast10,
    srq20,
    cageAid,
    asrm,
  ];

  static const games = [
    goNoGo,
    attention,
    memory,
    digitSpanBack,
    counting,
    middleFish,
    twoTap,
    luckyDoor,
  ];

  static const all = [...questionnaires, ...games];

  /// The validated questionnaires a therapist can run at the kiosk.
  static const _sessionQuestionnaires = [
    ghq12,
    ghq28,
    phq9,
    gad7,
    pss,
    rses,
    k10,
    dass21,
    audit,
    dast10,
    srq20,
    cageAid,
  ];

  /// Everything a therapist may SELECT for a kiosk session — questionnaires and
  /// the cognitive games. Games are optional: they are offered here so a
  /// therapist can add them, but are not included by default (see
  /// [defaultForSessions]). `isActive`/normalization key off this list, so a
  /// selected game is valid to save and run.
  static const activeForSessions = [
    ..._sessionQuestionnaires,
    ...games,
  ];

  /// The DEFAULT set a new physician starts with — questionnaires only. Games
  /// stay off until a therapist adds them (to their default, or per patient),
  /// so cognitive games at the kiosk are opt-in.
  static const defaultForSessions = _sessionQuestionnaires;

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
      'dass-21': dass21,
      'dass_21': dass21,
      'dast-10': dast10,
      'dast_10': dast10,
      'srq-20': srq20,
      'srq_20': srq20,
      'cage-aid': cageAid,
      'cage_aid': cageAid,
      'cage aid': cageAid,
      'go-no-go': goNoGo,
      'go_nogo': goNoGo,
      'go-no go': goNoGo,
      'spatial span': attention,
      'spatialspan': attention,
      'digit span': memory,
      'digitspan': memory,
      'digit span backward': digitSpanBack,
      'digit span back': digitSpanBack,
      'digitspanback': digitSpanBack,
      'digitspan backward': digitSpanBack,
      'counting game': counting,
      'middle fish': middleFish,
      'two tap': twoTap,
      'lucky door': luckyDoor,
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
      return List<String>.from(defaultForSessions);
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
        return 'Perceived Stress Scale';
      case rses:
        return 'RSES';
      case k10:
        return 'K10';
      case dass21:
        return 'DASS-21';
      case audit:
        return 'AUDIT';
      case dast10:
        return 'DAST-10';
      case srq20:
        return 'SRQ-20';
      case cageAid:
        return 'CAGE-AID';
      case asrm:
        return 'ASRM';
      case goNoGo:
        return 'Focus Game (Go/No-Go)';
      case attention:
        return 'Spatial Span';
      case memory:
        return 'Digit Span';
      case digitSpanBack:
        return 'Digit Span Backward';
      case counting:
        return 'Counting Game';
      case middleFish:
        return 'Middle Fish';
      case twoTap:
        return 'Two Tap';
      case luckyDoor:
        return 'Lucky Treasure';
      default:
        return id.toUpperCase();
    }
  }
}
