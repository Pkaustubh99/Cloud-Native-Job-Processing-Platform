import 'package:kiosk_core/kiosk_core.dart';

import 'mindcheck_repository.dart';

/// The structured + narrative result of summarizing a window of MindCheck
/// activity for one visit.
class VisitSummary {
  VisitSummary({
    required this.summaryText,
    required this.windowDays,
    required this.journalCount,
    required this.emaCount,
    required this.questionnaireCount,
    required this.dominantEmotions,
    required this.positivePercent,
    required this.moodAvg,
    required this.emotionalTone,
  });

  final String summaryText;
  final int windowDays;
  final int journalCount;
  final int emaCount;
  final int questionnaireCount;
  final List<String> dominantEmotions;
  final int? positivePercent;
  final double? moodAvg;
  final String emotionalTone;
}

/// Builds an emotionally-evaluated, rule-based summary from a patient's
/// MindCheck activity. No AI and no journal text leaves the clinic — the
/// evaluation uses the emotion tags, mood/EMA values and questionnaire totals
/// the patient already recorded.
abstract final class VisitSummaryBuilder {
  // Same vocabulary the feature builder uses, kept in sync intentionally.
  static const _positive = {
    'happy', 'calm', 'grateful', 'hopeful', 'content', 'excited', 'relaxed',
    'strong', 'good',
  };
  static const _negative = {
    'sad', 'anxious', 'angry', 'stressed', 'tired', 'lonely', 'hopeless',
    'worried', 'overwhelmed', 'frustrated', 'depressed',
  };

  /// [days] are the MindCheck day-cards in the window; newest-first is fine, the
  /// builder sorts internally.
  static VisitSummary build({
    required Participant participant,
    required List<MindCheckDay> days,
  }) {
    final sorted = [...days]..sort((a, b) => a.date.compareTo(b.date));

    var journalCount = 0;
    var emaCount = 0;
    final questionnaireTypes = <String>{};
    final emotionCounts = <String, int>{};
    var positive = 0;
    var negative = 0;
    final moodValues = <double>[];

    // For a simple trend: negative-emotion share in the first vs second half.
    final half = (sorted.length / 2).ceil();
    var firstHalfNeg = 0, firstHalfTotal = 0;
    var secondHalfNeg = 0, secondHalfTotal = 0;

    for (var i = 0; i < sorted.length; i++) {
      final day = sorted[i];
      emaCount += day.emaEntries;
      questionnaireTypes.addAll(day.questionnaires.keys);

      final mood = day.ema['mood'];
      if (mood != null) moodValues.add(mood);

      for (final j in day.journals) {
        journalCount++;
        for (final raw in j.emotions) {
          final e = raw.trim().toLowerCase();
          if (e.isEmpty) continue;
          emotionCounts[e] = (emotionCounts[e] ?? 0) + 1;
          final isPos = _positive.contains(e);
          final isNeg = _negative.contains(e);
          if (isPos) positive++;
          if (isNeg) negative++;
          if (isPos || isNeg) {
            if (i < half) {
              firstHalfTotal++;
              if (isNeg) firstHalfNeg++;
            } else {
              secondHalfTotal++;
              if (isNeg) secondHalfNeg++;
            }
          }
        }
      }
    }

    final windowDays = sorted.isEmpty
        ? 0
        : (_dayNum(sorted.last.date) - _dayNum(sorted.first.date)) + 1;

    final classified = positive + negative;
    final positivePercent =
        classified == 0 ? null : ((positive / classified) * 100).round();

    final tone = positivePercent == null
        ? ''
        : positivePercent >= 60
            ? 'mostly positive'
            : positivePercent >= 40
                ? 'mixed'
                : 'mostly negative';

    final moodAvg = moodValues.isEmpty
        ? null
        : moodValues.reduce((a, b) => a + b) / moodValues.length;

    final dominant = (emotionCounts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(3)
        .map((e) => e.key)
        .toList();

    final firstNegShare =
        firstHalfTotal == 0 ? null : firstHalfNeg / firstHalfTotal;
    final secondNegShare =
        secondHalfTotal == 0 ? null : secondHalfNeg / secondHalfTotal;

    final text = _narrative(
      participant: participant,
      windowDays: windowDays,
      journalCount: journalCount,
      emaCount: emaCount,
      questionnaireCount: questionnaireTypes.length,
      dominant: dominant,
      positivePercent: positivePercent,
      tone: tone,
      moodAvg: moodAvg,
      firstNegShare: firstNegShare,
      secondNegShare: secondNegShare,
    );

    return VisitSummary(
      summaryText: text,
      windowDays: windowDays,
      journalCount: journalCount,
      emaCount: emaCount,
      questionnaireCount: questionnaireTypes.length,
      dominantEmotions: dominant,
      positivePercent: positivePercent,
      moodAvg: moodAvg,
      emotionalTone: tone,
    );
  }

  static String _narrative({
    required Participant participant,
    required int windowDays,
    required int journalCount,
    required int emaCount,
    required int questionnaireCount,
    required List<String> dominant,
    required int? positivePercent,
    required String tone,
    required double? moodAvg,
    required double? firstNegShare,
    required double? secondNegShare,
  }) {
    final name = participant.name.trim().isNotEmpty
        ? participant.name.trim()
        : participant.displayName.trim().isNotEmpty
            ? participant.displayName.trim()
            : 'This patient';
    final who = StringBuffer(name);
    final bits = <String>[];
    if (participant.gender.trim().isNotEmpty) {
      bits.add(participant.gender.trim().toLowerCase());
    }
    if (participant.age != null) bits.add('aged ${participant.age}');
    if (bits.isNotEmpty) who.write(' (${bits.join(', ')})');

    final s = StringBuffer('$who. ');

    if (journalCount == 0 && emaCount == 0 && questionnaireCount == 0) {
      s.write('No MindCheck activity was recorded in this period. '
          'Encourage the patient to use the app between visits so a summary '
          'can be generated.');
      return s.toString();
    }

    final window = windowDays > 0 ? 'Over the last $windowDays day'
        '${windowDays == 1 ? '' : 's'}, ' : '';
    s.write('${window}the patient recorded ');
    final recorded = <String>[];
    if (journalCount > 0) {
      recorded.add('$journalCount journal '
          'entr${journalCount == 1 ? 'y' : 'ies'}');
    }
    if (emaCount > 0) {
      recorded.add('$emaCount daily check-in${emaCount == 1 ? '' : 's'}');
    }
    if (questionnaireCount > 0) {
      recorded.add('$questionnaireCount questionnaire'
          '${questionnaireCount == 1 ? '' : 's'}');
    }
    s.write('${_join(recorded)}. ');

    if (dominant.isNotEmpty) {
      s.write('Predominant emotions were ${_join(dominant)}. ');
    }
    if (positivePercent != null) {
      s.write('Emotional tone was $tone ($positivePercent% positive). ');
    }
    if (moodAvg != null) {
      final level = moodAvg >= 6.5
          ? 'a good'
          : moodAvg >= 4
              ? 'a neutral'
              : 'a low';
      s.write('Mood averaged ${moodAvg.toStringAsFixed(1)}/10, indicating '
          '$level state. ');
    }

    if (firstNegShare != null && secondNegShare != null) {
      const eps = 0.1;
      if (secondNegShare < firstNegShare - eps) {
        s.write('Negative emotions decreased over the period, suggesting '
            'improvement. ');
      } else if (secondNegShare > firstNegShare + eps) {
        s.write('Negative emotions increased over the period, which may need '
            'attention. ');
      } else {
        s.write('Emotional pattern stayed broadly stable over the period. ');
      }
    }

    s.write('This summary is generated from the patient\'s own MindCheck '
        'entries. Response prediction is still in beta and shown separately.');
    return s.toString();
  }

  static String _join(List<String> items) {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.first;
    if (items.length == 2) return '${items[0]} and ${items[1]}';
    return '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
  }

  /// Rough day index from a YYYY-MM-DD string, for window length.
  static int _dayNum(String date) {
    final p = date.split('-');
    if (p.length != 3) return 0;
    final y = int.tryParse(p[0]) ?? 0;
    final m = int.tryParse(p[1]) ?? 0;
    final d = int.tryParse(p[2]) ?? 0;
    return DateTime(y, m, d).millisecondsSinceEpoch ~/ (1000 * 60 * 60 * 24);
  }
}
