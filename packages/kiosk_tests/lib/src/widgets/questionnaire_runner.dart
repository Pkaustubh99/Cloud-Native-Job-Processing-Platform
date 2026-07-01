import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import 'question_screen.dart';
import 'test_exit.dart';

Future<Map<String, dynamic>> runQuestionnaire({
  required BuildContext navigatorContext,
  required Locale locale,
  required KioskLocalizations l10n,
  required String title,
  required String prompt,
  required List<String> itemLabels,
  required List<String> optionLabels,
  List<List<String>>? optionLabelsPerItem,
  List<List<int>>? optionScoresPerItem,
  bool Function(int itemIndex, List<int> priorScoredValues)? shouldSkipItem,
  int Function(List<int> rawValues)? scoreFromValues,
  String Function(int score)? severityBandForScore,
}) async {
  final result = await Navigator.of(navigatorContext).push<Map<String, dynamic>>(
    MaterialPageRoute(
      // Block the Android system back button/gesture so an in-progress
      // questionnaire cannot be silently discarded (which would skip saving
      // its result). In-questionnaire navigation uses the on-screen Back
      // control; leaving entirely goes through the explicit exit action.
      builder: (_) => PopScope(
        canPop: false,
        child: Localizations.override(
          context: navigatorContext,
          locale: locale,
          child: _QuestionnaireFlowScreen(
            title: title,
            prompt: prompt,
            itemLabels: itemLabels,
            optionLabels: optionLabels,
            optionLabelsPerItem: optionLabelsPerItem,
            optionScoresPerItem: optionScoresPerItem,
            shouldSkipItem: shouldSkipItem,
            scoreFromValues: scoreFromValues,
            severityBandForScore: severityBandForScore,
          ),
        ),
      ),
    ),
  );
  if (result == null) {
    throw const TestSkippedException();
  }
  return result;
}

class _QuestionnaireFlowScreen extends StatefulWidget {
  const _QuestionnaireFlowScreen({
    required this.title,
    required this.prompt,
    required this.itemLabels,
    required this.optionLabels,
    this.optionLabelsPerItem,
    this.optionScoresPerItem,
    this.shouldSkipItem,
    this.scoreFromValues,
    this.severityBandForScore,
  });

  final String title;
  final String prompt;
  final List<String> itemLabels;
  final List<String> optionLabels;
  final List<List<String>>? optionLabelsPerItem;
  final List<List<int>>? optionScoresPerItem;
  final bool Function(int itemIndex, List<int> priorScoredValues)? shouldSkipItem;
  final int Function(List<int> rawValues)? scoreFromValues;
  final String Function(int score)? severityBandForScore;

  @override
  State<_QuestionnaireFlowScreen> createState() => _QuestionnaireFlowScreenState();
}

class _QuestionnaireFlowScreenState extends State<_QuestionnaireFlowScreen> {
  final _startedAt = DateTime.now();
  final _rawValues = <int>[];
  final _items = <Map<String, dynamic>>[];
  final _shownOrder = <int>[];

  late int _currentItemIndex;
  int? _initialSelection;
  var _revision = 0;

  @override
  void initState() {
    super.initState();
    _currentItemIndex = _firstShowableIndex();
  }

  int _firstShowableIndex() {
    final next = _nextShowableFrom(-1);
    if (next == null) {
      throw StateError('Questionnaire has no showable items');
    }
    return next;
  }

  int? _nextShowableFrom(int from) {
    for (var i = from + 1; i < widget.itemLabels.length; i++) {
      if (widget.shouldSkipItem != null &&
          widget.shouldSkipItem!(i, _rawValues)) {
        _recordSkip(i);
        continue;
      }
      return i;
    }
    return null;
  }

  void _recordSkip(int itemIndex) {
    _rawValues.add(0);
    _items.add({
      'index': itemIndex + 1,
      'value': 0,
      'skipped': true,
      'responseTimeMs': 0,
    });
  }

  List<String> _optionsFor(int itemIndex) {
    if (widget.optionLabelsPerItem != null &&
        itemIndex < widget.optionLabelsPerItem!.length) {
      return widget.optionLabelsPerItem![itemIndex];
    }
    return widget.optionLabels;
  }

  int _scoredValue(int itemIndex, int selectedIndex) {
    if (widget.optionScoresPerItem != null &&
        itemIndex < widget.optionScoresPerItem!.length &&
        selectedIndex < widget.optionScoresPerItem![itemIndex].length) {
      return widget.optionScoresPerItem![itemIndex][selectedIndex];
    }
    return selectedIndex;
  }

  void _onAnswer(QuestionAnswer answer) {
    final scoredValue = _scoredValue(_currentItemIndex, answer.value);
    _rawValues.add(scoredValue);
    _items.add({
      'index': _currentItemIndex + 1,
      'value': scoredValue,
      'selectedIndex': answer.value,
      'responseTimeMs': answer.responseTimeMs,
    });
    _shownOrder.add(_currentItemIndex);
    _initialSelection = null;

    final next = _nextShowableFrom(_currentItemIndex);
    if (next == null) {
      _finish();
      return;
    }

    setState(() {
      _currentItemIndex = next;
      _revision++;
    });
  }

  void _onBack() {
    if (_shownOrder.isEmpty) return;

    final targetIndex = _shownOrder.removeLast();
    int? previousSelection;

    while (_items.isNotEmpty) {
      final lastItemIndex = (_items.last['index'] as int) - 1;
      if (lastItemIndex >= targetIndex) {
        if (lastItemIndex == targetIndex) {
          previousSelection = _items.last['selectedIndex'] as int?;
        }
        _items.removeLast();
        _rawValues.removeLast();
      } else {
        break;
      }
    }

    setState(() {
      _currentItemIndex = targetIndex;
      _initialSelection = previousSelection;
      _revision++;
    });
  }

  void _finish() {
    final totalDurationMs = DateTime.now().difference(_startedAt).inMilliseconds;
    final totalScore = widget.scoreFromValues != null
        ? widget.scoreFromValues!(_rawValues)
        : _rawValues.fold<int>(0, (a, b) => a + b);

    Navigator.of(context).pop({
      'items': _items,
      'totalScore': totalScore,
      'totalDurationMs': totalDurationMs,
      if (widget.severityBandForScore != null)
        'severityBand': widget.severityBandForScore!(totalScore),
    });
  }

  @override
  Widget build(BuildContext context) {
    return QuestionScreen(
      key: ValueKey('$_currentItemIndex-$_revision'),
      title: widget.title,
      prompt: widget.prompt,
      itemLabel: widget.itemLabels[_currentItemIndex],
      options: _optionsFor(_currentItemIndex),
      questionIndex: _currentItemIndex + 1,
      totalQuestions: widget.itemLabels.length,
      progress: (_currentItemIndex + 1) / widget.itemLabels.length,
      initialSelectedIndex: _initialSelection,
      onAnswer: _onAnswer,
      onBack: _shownOrder.isNotEmpty ? _onBack : null,
    );
  }
}

int phq9SeverityBandScore(List<int> values) =>
    values.fold(0, (a, b) => a + b);

String phq9SeverityLabel(int score) {
  if (score <= 4) return 'minimal';
  if (score <= 9) return 'mild';
  if (score <= 14) return 'moderate';
  if (score <= 19) return 'moderately_severe';
  return 'severe';
}

String gad7SeverityLabel(int score) {
  if (score <= 4) return 'minimal';
  if (score <= 9) return 'mild';
  if (score <= 14) return 'moderate';
  return 'severe';
}

/// GHQ-12 positively worded items (1-based): 1, 3, 4, 7, 8, 12.
const _ghq12PositiveItems = {0, 2, 3, 6, 7, 11};

/// Standard GHQ-12 case score (0–12, bimodal scoring).
int calculateGhq12CaseScore(List<int> answers) {
  var total = 0;
  for (var i = 0; i < answers.length; i++) {
    final value = answers[i];
    if (_ghq12PositiveItems.contains(i)) {
      total += value <= 1 ? 1 : 0;
    } else {
      total += value >= 2 ? 1 : 0;
    }
  }
  return total;
}

/// GHQ-12 Likert distress sum (0–36) with reverse scoring on positive items.
int calculateGhq12LikertScore(List<int> answers) {
  var total = 0;
  for (var i = 0; i < answers.length; i++) {
    final value = answers[i];
    total += _ghq12PositiveItems.contains(i) ? 3 - value : value;
  }
  return total;
}

String ghq12SeverityLabel(int caseScore) {
  if (caseScore <= 3) return 'normal';
  return 'elevated_distress';
}

int calculateGhq28LikertScore(List<int> answers) =>
    answers.fold(0, (a, b) => a + b);

String ghq28SeverityLabel(int score) {
  if (score <= 23) return 'normal';
  if (score <= 47) return 'mild';
  if (score <= 71) return 'moderate';
  return 'severe';
}

int calculatePssScore(List<int> answers) {
  const reversed = {3, 4, 6, 7};
  var total = 0;
  for (var i = 0; i < answers.length; i++) {
    total += reversed.contains(i) ? 4 - answers[i] : answers[i];
  }
  return total;
}

String pssSeverityLabel(int score) {
  if (score <= 13) return 'low';
  if (score <= 26) return 'moderate';
  return 'high';
}

int calculateAuditScore(List<int> answers) =>
    answers.fold<int>(0, (sum, value) => sum + value);

String auditSeverityLabel(int score) {
  if (score <= 7) return 'low_risk';
  if (score <= 15) return 'hazardous';
  if (score <= 19) return 'harmful';
  return 'dependence';
}

int calculateDast10Score(List<int> answers) {
  const yesPoints = {0, 1, 2, 3, 5, 8, 9};
  const noPoints = {4, 6, 7};
  var total = 0;
  for (var i = 0; i < answers.length; i++) {
    final value = answers[i];
    if (yesPoints.contains(i) && value == 1) total++;
    if (noPoints.contains(i) && value == 0) total++;
  }
  return total;
}

String dast10SeverityLabel(int score) {
  if (score == 0) return 'none';
  if (score <= 2) return 'low';
  if (score <= 5) return 'moderate';
  if (score <= 8) return 'substantial';
  return 'severe';
}

int calculateSrq20Score(List<int> answers) =>
    answers.where((value) => value == 1).length;

String srq20SeverityLabel(int score) {
  if (score < 8) return 'below_cutoff';
  return 'probable_case';
}

int calculateCageAidScore(List<int> answers) =>
    answers.where((value) => value == 1).length;

String cageAidSeverityLabel(int score) {
  if (score < 2) return 'negative_screen';
  return 'positive_screen';
}

/// WHO AUDIT frequency scale scores (0–4) for items 1–8.
const auditFrequencyScores = [0, 1, 2, 3, 4];

/// WHO AUDIT injury/concern scale scores for items 9–10.
const auditConcernScores = [0, 2, 4];

/// Skips AUDIT Q2–Q3 when Q1 is "Never" (scored 0 per WHO guidance).
bool auditShouldSkipItem(int itemIndex, List<int> priorScoredValues) {
  if (itemIndex == 1 || itemIndex == 2) {
    return priorScoredValues.isNotEmpty && priorScoredValues[0] == 0;
  }
  return false;
}

int calculateRsesScore(List<int> answers) {
  const negative = {2, 4, 7, 8, 9};
  var total = 0;
  for (var i = 0; i < answers.length; i++) {
    total += negative.contains(i) ? 3 - answers[i] : answers[i];
  }
  return total;
}

int calculateK10Score(List<int> answers) =>
    answers.fold<int>(0, (sum, value) => sum + value);

String k10SeverityLabel(int score) {
  if (score <= 19) return 'low';
  if (score <= 24) return 'mild';
  if (score <= 29) return 'moderate';
  return 'severe';
}

/// DASS-21 subscale item indices (0-based).
const _dass21DepressionItems = {2, 4, 9, 12, 15, 16, 20};
const _dass21AnxietyItems = {1, 3, 6, 8, 14, 18, 19};
const _dass21StressItems = {0, 5, 7, 10, 11, 13, 17};

class Dass21Scores {
  const Dass21Scores({
    required this.depression,
    required this.anxiety,
    required this.stress,
  });

  final int depression;
  final int anxiety;
  final int stress;
}

int _dass21SubscaleSum(List<int> answers, Set<int> indices) {
  var sum = 0;
  for (final i in indices) {
    sum += answers[i];
  }
  return sum * 2;
}

Dass21Scores calculateDass21Scores(List<int> answers) {
  return Dass21Scores(
    depression: _dass21SubscaleSum(answers, _dass21DepressionItems),
    anxiety: _dass21SubscaleSum(answers, _dass21AnxietyItems),
    stress: _dass21SubscaleSum(answers, _dass21StressItems),
  );
}

String dass21DepressionSeverity(int score) {
  if (score <= 9) return 'normal';
  if (score <= 13) return 'mild';
  if (score <= 20) return 'moderate';
  if (score <= 27) return 'severe';
  return 'extremely_severe';
}

String dass21AnxietySeverity(int score) {
  if (score <= 7) return 'normal';
  if (score <= 9) return 'mild';
  if (score <= 14) return 'moderate';
  if (score <= 19) return 'severe';
  return 'extremely_severe';
}

String dass21StressSeverity(int score) {
  if (score <= 14) return 'normal';
  if (score <= 18) return 'mild';
  if (score <= 25) return 'moderate';
  if (score <= 33) return 'severe';
  return 'extremely_severe';
}
