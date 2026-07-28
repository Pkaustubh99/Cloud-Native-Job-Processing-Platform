import 'test_ids.dart';

/// Defines all metric keys per test for admin visibility toggles.
abstract final class MetricRegistry {
  static List<String> keysForTest(String testId) {
    switch (testId) {
      case TestIds.ghq12:
        return _ghq12Keys();
      case TestIds.ghq28:
        return _ghq28Keys();
      case TestIds.phq9:
        return _phq9Keys();
      case TestIds.gad7:
        return _gad7Keys();
      case TestIds.pss:
        return _pssKeys();
      case TestIds.rses:
        return _rsesKeys();
      case TestIds.k10:
        return _k10Keys();
      case TestIds.dass21:
        return _dass21Keys();
      case TestIds.audit:
        return _auditKeys();
      case TestIds.dast10:
        return _dast10Keys();
      case TestIds.srq20:
        return _srq20Keys();
      case TestIds.cageAid:
        return _cageAidKeys();
      case TestIds.asrm:
        return _asrmKeys();
      case TestIds.goNoGo:
        return _goNoGoKeys();
      case TestIds.attention:
        return _attentionKeys();
      case TestIds.memory:
        return _memoryKeys();
      case TestIds.digitSpanBack:
        return _digitSpanBackKeys();
      case TestIds.counting:
        return _countingKeys();
      case TestIds.middleFish:
        return _middleFishKeys();
      case TestIds.twoTap:
        return _twoTapKeys();
      case TestIds.luckyDoor:
        return _luckyDoorKeys();
      default:
        return [];
    }
  }

  static List<String> allKeys() {
    return [
      for (final id in TestIds.all) ...keysForTest(id),
    ];
  }

  static List<String> _ghq12Keys() {
    final keys = <String>[
      'ghq12_totalScore',
      'ghq12_likertTotalScore',
      'ghq12_totalDurationMs',
      'ghq12_severityBand',
    ];
    for (var i = 1; i <= 12; i++) {
      keys.addAll([
        'ghq12_item_${i}_value',
        'ghq12_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _ghq28Keys() {
    final keys = <String>[
      'ghq28_totalScore',
      'ghq28_totalDurationMs',
      'ghq28_severityBand',
    ];
    for (var i = 1; i <= 28; i++) {
      keys.addAll([
        'ghq28_item_${i}_value',
        'ghq28_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _phq9Keys() {
    final keys = <String>[
      'phq9_totalScore',
      'phq9_totalDurationMs',
      'phq9_severityBand',
    ];
    for (var i = 1; i <= 9; i++) {
      keys.addAll([
        'phq9_item_${i}_value',
        'phq9_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _gad7Keys() {
    final keys = <String>[
      'gad7_totalScore',
      'gad7_totalDurationMs',
      'gad7_severityBand',
    ];
    for (var i = 1; i <= 7; i++) {
      keys.addAll([
        'gad7_item_${i}_value',
        'gad7_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _pssKeys() {
    final keys = <String>[
      'pss_totalScore',
      'pss_totalDurationMs',
      'pss_severityBand',
    ];
    for (var i = 1; i <= 10; i++) {
      keys.addAll([
        'pss_item_${i}_value',
        'pss_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _rsesKeys() {
    final keys = <String>['rses_totalScore', 'rses_totalDurationMs'];
    for (var i = 1; i <= 10; i++) {
      keys.addAll([
        'rses_item_${i}_value',
        'rses_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _k10Keys() {
    final keys = <String>[
      'k10_totalScore',
      'k10_totalDurationMs',
      'k10_severityBand',
    ];
    for (var i = 1; i <= 10; i++) {
      keys.addAll([
        'k10_item_${i}_value',
        'k10_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _dass21Keys() {
    final keys = <String>[
      'dass21_totalScore',
      'dass21_depressionScore',
      'dass21_anxietyScore',
      'dass21_stressScore',
      'dass21_depressionSeverity',
      'dass21_anxietySeverity',
      'dass21_stressSeverity',
      'dass21_totalDurationMs',
    ];
    for (var i = 1; i <= 21; i++) {
      keys.addAll([
        'dass21_item_${i}_value',
        'dass21_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _auditKeys() {
    final keys = <String>[
      'audit_totalScore',
      'audit_totalDurationMs',
      'audit_severityBand',
    ];
    for (var i = 1; i <= 10; i++) {
      keys.addAll([
        'audit_item_${i}_value',
        'audit_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _dast10Keys() {
    final keys = <String>[
      'dast10_totalScore',
      'dast10_totalDurationMs',
      'dast10_severityBand',
    ];
    for (var i = 1; i <= 10; i++) {
      keys.addAll([
        'dast10_item_${i}_value',
        'dast10_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _srq20Keys() {
    final keys = <String>[
      'srq20_totalScore',
      'srq20_totalDurationMs',
      'srq20_severityBand',
    ];
    for (var i = 1; i <= 20; i++) {
      keys.addAll([
        'srq20_item_${i}_value',
        'srq20_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _cageAidKeys() {
    final keys = <String>[
      'cageaid_totalScore',
      'cageaid_totalDurationMs',
      'cageaid_severityBand',
    ];
    for (var i = 1; i <= 4; i++) {
      keys.addAll([
        'cageaid_item_${i}_value',
        'cageaid_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  /// ASRM (Altman Self-Rating Mania Scale) — stub keys for future implementation.
  static List<String> _asrmKeys() {
    final keys = <String>[
      'asrm_totalScore',
      'asrm_totalDurationMs',
    ];
    for (var i = 1; i <= 5; i++) {
      keys.addAll([
        'asrm_item_${i}_value',
        'asrm_item_${i}_responseTimeMs',
      ]);
    }
    return keys;
  }

  static List<String> _goNoGoKeys() => [
        'gonogo_totalTrials',
        'gonogo_hits',
        'gonogo_misses',
        'gonogo_falseAlarms',
        'gonogo_correctRejections',
        'gonogo_averageReactionTime',
        'gonogo_inhibitionScore',
        'gonogo_totalDurationMs',
      ];

  static List<String> _attentionKeys() => [
        'attention_totalTrials',
        'attention_correctSequences',
        'attention_longestSequence',
        'attention_averageSpan',
        'attention_accuracy',
        'attention_averageReactionTime',
        'attention_totalDurationMs',
      ];

  static List<String> _memoryKeys() => [
        'memory_totalTrials',
        'memory_correctRecalls',
        'memory_averageDigitSpan',
        'memory_longestSpan',
        'memory_averageReactionTime',
        'memory_accuracy',
        'memory_totalDurationMs',
      ];

  static List<String> _digitSpanBackKeys() => [
        'digitspanback_totalTrials',
        'digitspanback_correctRecalls',
        'digitspanback_averageDigitSpan',
        'digitspanback_longestSpan',
        'digitspanback_averageReactionTime',
        'digitspanback_accuracy',
        'digitspanback_totalDurationMs',
      ];

  static List<String> _countingKeys() => [
        'counting_totalSteps',
        'counting_correctSteps',
        'counting_incorrectSteps',
        'counting_averageReactionTime',
        'counting_accuracy',
        'counting_totalTime',
        'counting_totalDurationMs',
      ];

  static List<String> _middleFishKeys() => [
        'middlefish_totalTrials',
        'middlefish_correctTrials',
        'middlefish_accuracy',
        'middlefish_averageReactionTime',
        'middlefish_congruentAccuracy',
        'middlefish_incongruentAccuracy',
        'middlefish_practiceAttempts',
        'middlefish_totalDurationMs',
      ];

  static List<String> _twoTapKeys() => [
        'twotap_totalBlocks',
        'twotap_focusScore',
        'twotap_totalTaps',
        'twotap_averageReactionTime',
        'twotap_totalDurationMs',
      ];

  static List<String> _luckyDoorKeys() => [
        'luckydoor_totalTrials',
        'luckydoor_totalCoins',
        'luckydoor_rareLossChoices',
        'luckydoor_rareGainChoices',
        'luckydoor_rewardSetId',
        'luckydoor_block2RewardSetId',
        'luckydoor_totalDurationMs',
      ];

  /// Filters [metrics] map for physician view using flat visibility keys.
  static Map<String, dynamic> filterMetrics(
    Map<String, dynamic> metrics,
    Map<String, bool> visibility, {
    bool showAll = false,
  }) {
    if (showAll) return metrics;
    return Map.fromEntries(
      metrics.entries.where((e) => visibility[e.key] != false),
    );
  }

  /// Flattened, visibility-filtered, sorted (label, value) rows for a test —
  /// the shared basis for the on-screen metrics panel and the PDF export.
  static List<MapEntry<String, String>> visibleMetricRows({
    required String testId,
    required Map<String, dynamic> rawMetrics,
    Map<String, bool> metricVisibility = const {},
    bool showAll = false,
    bool includeTestNameInLabels = false,
  }) {
    final flat = flattenTestMetrics(testId, rawMetrics);
    final visible = filterMetrics(flat, metricVisibility, showAll: showAll);
    final entries = visible.entries.toList()
      ..sort((a, b) => displaySortOrder(a.key).compareTo(displaySortOrder(b.key)));
    return entries
        .map((e) => MapEntry(
              displayLabel(e.key, includeTestName: includeTestNameInLabels),
              formatValue(e.key, e.value),
            ))
        .toList();
  }

  /// Flattens nested test result metrics into registry keys.
  static Map<String, dynamic> flattenTestMetrics(
    String testId,
    Map<String, dynamic> metrics,
  ) {
    final flat = <String, dynamic>{};
    final prefix = '${testId}_';

    if (metrics['totalScore'] != null) {
      flat['${prefix}totalScore'] = metrics['totalScore'];
    }
    if (metrics['totalDurationMs'] != null) {
      flat['${prefix}totalDurationMs'] = metrics['totalDurationMs'];
    }
    if (metrics['severityBand'] != null) {
      flat['${prefix}severityBand'] = metrics['severityBand'];
    }

    final items = metrics['items'] as List?;
    if (items != null) {
      for (final raw in items) {
        if (raw is! Map) continue;
        final index = raw['index'];
        if (index == null) continue;
        final i = index is int ? index : int.tryParse(index.toString()) ?? 0;
        if (raw['value'] != null) {
          flat['${prefix}item_${i}_value'] = raw['value'];
        }
        if (raw['responseTimeMs'] != null) {
          flat['${prefix}item_${i}_responseTimeMs'] = raw['responseTimeMs'];
        }
      }
    }

    for (final entry in metrics.entries) {
      if (entry.key == 'items') continue;
      final value = entry.value;
      if (value is num || value is String || value is bool) {
        flat['$prefix${entry.key}'] = value;
      }
    }

    return flat;
  }

  /// User-facing label for a flat metric key (e.g. `phq9_item_3_responseTimeMs`).
  static String displayLabel(String key, {bool includeTestName = true}) {
    for (final testId in TestIds.all) {
      final prefix = '${testId}_';
      if (key.startsWith(prefix)) {
        final suffix = key.substring(prefix.length);
        final metricLabel = _suffixLabel(suffix);
        if (!includeTestName) return metricLabel;
        return '${TestIds.displayName(testId)} — $metricLabel';
      }
    }
    return _titleCase(key.replaceAll('_', ' '));
  }

  /// Formatted value for display (durations, severity, Likert scores).
  static String formatValue(String key, dynamic value) {
    if (value == null) return '—';

    if (key.endsWith('totalDurationMs') || key.endsWith('responseTimeMs')) {
      if (value is num) {
        if (value >= 1000) {
          return '${(value / 1000).toStringAsFixed(1)} s';
        }
        return '${value.round()} ms';
      }
    }

    if (key.endsWith('severityBand') && value is String) {
      return _titleCase(value.replaceAll('_', ' '));
    }

    if (key.endsWith('Severity') && value is String) {
      return _titleCase(value.replaceAll('_', ' '));
    }

    if (key.endsWith('_value') && value is int && value >= 0 && value <= 4) {
      if (key.startsWith('${TestIds.ghq12}_') ||
          key.startsWith('${TestIds.ghq28}_')) {
        return '$value — ${_ghq12OptionLabel(value)}';
      }
      if (key.startsWith('${TestIds.k10}_') ||
          key.startsWith('${TestIds.pss}_')) {
        return '$value — ${_frequencyOptionLabel(value)}';
      }
      if (key.startsWith('${TestIds.dass21}_')) {
        return '$value — ${_dass21OptionLabel(value)}';
      }
      if (_isYesNoItemKey(key) && (value == 0 || value == 1)) {
        return '$value — ${_yesNoLabel(value)}';
      }
      if (value <= 3) {
        return '$value — ${_likertLabel(value)}';
      }
    }

    return value.toString();
  }

  /// Sort order for metric cards (summary first, then items).
  static int displaySortOrder(String key) {
    if (key.endsWith('totalScore')) return 0;
    if (key.endsWith('depressionScore')) return 1;
    if (key.endsWith('anxietyScore')) return 2;
    if (key.endsWith('stressScore')) return 3;
    if (key.endsWith('severityBand')) return 4;
    if (key.endsWith('depressionSeverity')) return 5;
    if (key.endsWith('anxietySeverity')) return 6;
    if (key.endsWith('stressSeverity')) return 7;
    if (key.endsWith('totalDurationMs')) return 8;
    final item = RegExp(r'item_(\d+)_(value|responseTimeMs)$').firstMatch(key);
    if (item != null) {
      final index = int.parse(item.group(1)!);
      final kind = item.group(2) == 'value' ? 0 : 1;
      return 100 + index * 10 + kind;
    }
    return 1000;
  }

  static const _ghq12OptionLabels = [
    'Not at all',
    'No more than usual',
    'Rather more than usual',
    'Much more than usual',
  ];

  static String _ghq12OptionLabel(int value) => value < _ghq12OptionLabels.length
      ? _ghq12OptionLabels[value]
      : 'Unknown';

  static const _frequencyOptionLabels = [
    'None of the time',
    'A little of the time',
    'Some of the time',
    'Most of the time',
    'All of the time',
  ];

  static String _frequencyOptionLabel(int value) =>
      value < _frequencyOptionLabels.length
          ? _frequencyOptionLabels[value]
          : 'Unknown';

  static const _dass21OptionLabels = [
    'Did not apply to me at all',
    'Applied to me to some degree, or some of the time',
    'Applied to me to a considerable degree, or a good part of the time',
    'Applied to me very much, or most of the time',
  ];

  static String _dass21OptionLabel(int value) =>
      value < _dass21OptionLabels.length
          ? _dass21OptionLabels[value]
          : 'Unknown';

  static bool _isYesNoItemKey(String key) {
    return key.endsWith('_value') &&
        (key.startsWith('${TestIds.dast10}_') ||
            key.startsWith('${TestIds.srq20}_') ||
            key.startsWith('${TestIds.cageAid}_'));
  }

  static String _yesNoLabel(int value) => value == 1 ? 'Yes' : 'No';

  static const _likertLabels = [
    'Not at all',
    'Several days',
    'More than half the days',
    'Nearly every day',
  ];

  static String _likertLabel(int value) =>
      value < _likertLabels.length ? _likertLabels[value] : 'Unknown';

  static String _suffixLabel(String suffix) {
    final itemValue = RegExp(r'^item_(\d+)_value$').firstMatch(suffix);
    if (itemValue != null) {
      return 'Item ${itemValue.group(1)} score';
    }

    final itemTime = RegExp(r'^item_(\d+)_responseTimeMs$').firstMatch(suffix);
    if (itemTime != null) {
      return 'Item ${itemTime.group(1)} response time';
    }

    switch (suffix) {
      case 'totalScore':
        return 'Total score';
      case 'totalDurationMs':
        return 'Total duration';
      case 'severityBand':
        return 'Severity';
      case 'depressionScore':
        return 'Depression score';
      case 'anxietyScore':
        return 'Anxiety score';
      case 'stressScore':
        return 'Stress score';
      case 'depressionSeverity':
        return 'Depression severity';
      case 'anxietySeverity':
        return 'Anxiety severity';
      case 'stressSeverity':
        return 'Stress severity';
      default:
        return _titleCase(_splitCamel(suffix).join(' '));
    }
  }

  static String _titleCase(String input) {
    if (input.isEmpty) return input;
    return input
        .split(RegExp(r'\s+'))
        .map(
          (w) => w.isEmpty
              ? w
              : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  static List<String> _splitCamel(String input) {
    return input
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (m) => '${m[1]} ${m[2]}',
        )
        .split(RegExp(r'[_\s]+'))
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
