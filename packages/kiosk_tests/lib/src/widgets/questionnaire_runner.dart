import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import 'question_screen.dart';

Future<Map<String, dynamic>> runQuestionnaire({
  required BuildContext navigatorContext,
  required Locale locale,
  required KioskLocalizations l10n,
  required String title,
  required String prompt,
  required List<String> itemLabels,
  required List<String> optionLabels,
  int Function(List<int> rawValues)? scoreFromValues,
  String Function(int score)? severityBandForScore,
}) async {
  final startedAt = DateTime.now();
  final items = <Map<String, dynamic>>[];
  final rawValues = <int>[];

  for (var i = 0; i < itemLabels.length; i++) {
    final index = i + 1;
    final result = await Navigator.of(navigatorContext).push<QuestionAnswer>(
      MaterialPageRoute(
        builder: (_) => Localizations.override(
          context: navigatorContext,
          locale: locale,
          child: QuestionScreen(
            title: title,
            prompt: prompt,
            itemLabel: itemLabels[i],
            options: optionLabels,
            questionIndex: index,
            totalQuestions: itemLabels.length,
            progress: index / itemLabels.length,
          ),
        ),
      ),
    );
    if (result == null) {
      throw StateError('Questionnaire cancelled at item $index');
    }
    rawValues.add(result.value);
    items.add({
      'index': index,
      'value': result.value,
      'responseTimeMs': result.responseTimeMs,
    });
  }

  final totalDurationMs = DateTime.now().difference(startedAt).inMilliseconds;
  final totalScore = scoreFromValues != null
      ? scoreFromValues(rawValues)
      : rawValues.fold<int>(0, (a, b) => a + b);

  return {
    'items': items,
    'totalScore': totalScore,
    'totalDurationMs': totalDurationMs,
    if (severityBandForScore != null)
      'severityBand': severityBandForScore(totalScore),
  };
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
