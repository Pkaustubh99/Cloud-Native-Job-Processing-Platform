import 'package:flutter/material.dart';

import 'likert_question_screen.dart';

/// Runs a 0–3 Likert questionnaire; returns standard metrics payload.
Future<Map<String, dynamic>> runLikertQuestionnaire({
  required BuildContext navigatorContext,
  required String title,
  required String prompt,
  required List<String> itemLabels,
  String Function(int score)? severityBandForScore,
}) async {
  final startedAt = DateTime.now();
  final items = <Map<String, dynamic>>[];

  for (var i = 0; i < itemLabels.length; i++) {
    final index = i + 1;
    final result = await Navigator.of(navigatorContext).push<LikertAnswerResult>(
      MaterialPageRoute(
        builder: (_) => LikertQuestionScreen(
          title: title,
          prompt: prompt,
          itemLabel: itemLabels[i],
          questionIndex: index,
          totalQuestions: itemLabels.length,
        ),
      ),
    );
    if (result == null) {
      throw StateError('Questionnaire cancelled at item $index');
    }
    items.add({
      'index': index,
      'value': result.value,
      'responseTimeMs': result.responseTimeMs,
    });
  }

  final totalScore = items.fold<int>(
    0,
    (sum, item) => sum + (item['value'] as int),
  );
  final totalDurationMs = DateTime.now().difference(startedAt).inMilliseconds;

  return {
    'items': items,
    'totalScore': totalScore,
    'totalDurationMs': totalDurationMs,
    if (severityBandForScore != null)
      'severityBand': severityBandForScore(totalScore),
  };
}

String phq9SeverityBand(int score) {
  if (score <= 4) return 'minimal';
  if (score <= 9) return 'mild';
  if (score <= 14) return 'moderate';
  if (score <= 19) return 'moderately_severe';
  return 'severe';
}

String gad7SeverityBand(int score) {
  if (score <= 4) return 'minimal';
  if (score <= 9) return 'mild';
  if (score <= 14) return 'moderate';
  return 'severe';
}
