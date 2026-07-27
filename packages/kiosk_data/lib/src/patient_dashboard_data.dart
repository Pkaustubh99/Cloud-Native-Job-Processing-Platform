import 'mindcheck_repository.dart';

/// Aggregates a patient's MindCheck activity into weekly series for the summary
/// dashboard charts. Pure and testable — no Firebase here.
///
/// "Week N" is counted from the patient's first recorded activity (week 1 =
/// first 7 days). Values per week are averages of whatever was recorded that
/// week; a week with no data for a metric is null (a gap in the chart).
class PatientDashboardData {
  PatientDashboardData({
    required this.weekLabels,
    required this.questionnaireByWeek,
    required this.emaByWeek,
    required this.gameAccuracyByWeek,
    required this.gameReactionByWeek,
    required this.journalPositiveByWeek,
    required this.journalNegativeByWeek,
    required this.questionnaireCount,
    required this.emaCount,
    required this.journalCount,
    required this.gamesCount,
    required this.daysSinceStart,
  });

  /// e.g. ['Week 1', 'Week 2', 'Week 3'].
  final List<String> weekLabels;

  /// Questionnaire total → per-week average (aligned to [weekLabels]).
  /// Keys use display names: 'PHQ-9', 'GAD-7', 'PSS', 'RSES'.
  final Map<String, List<double?>> questionnaireByWeek;

  /// EMA metric → per-week average. Keys: 'Mood', 'Distress', 'Energy', 'Sleep'.
  final Map<String, List<double?>> emaByWeek;

  /// Average game accuracy (0–100) per week; null where no games that week.
  final List<double?> gameAccuracyByWeek;

  /// Average game reaction time (ms) per week; null where no games that week.
  final List<double?> gameReactionByWeek;

  /// Count of positive / negative emotion tags in journals per week (for the
  /// emotional-balance chart — the graphical version of the narrative).
  final List<int> journalPositiveByWeek;
  final List<int> journalNegativeByWeek;

  final int questionnaireCount;
  final int emaCount;
  final int journalCount;
  final int gamesCount;
  final int daysSinceStart;

  bool get isEmpty =>
      questionnaireCount == 0 &&
      emaCount == 0 &&
      journalCount == 0 &&
      gamesCount == 0;

  static const _positiveEmotions = {
    'happy', 'calm', 'grateful', 'hopeful', 'content', 'excited', 'relaxed',
    'strong', 'good',
  };
  static const _negativeEmotions = {
    'sad', 'anxious', 'angry', 'stressed', 'tired', 'lonely', 'hopeless',
    'worried', 'overwhelmed', 'frustrated', 'depressed',
  };

  /// Clinical max per questionnaire, for normalizing a radar/0–1 view.
  static const questionnaireMax = {
    'PHQ-9': 27.0,
    'GAD-7': 21.0,
    'PSS': 40.0,
    'RSES': 30.0,
  };

  static const _questionnaireFields = {
    'PHQ-9': 'PHQ-9',
    'GAD-7': 'GAD-7',
    'PSS': 'PSS',
    'RSES': 'RSES',
  };

  static const _emaKeys = {
    'mood': 'Mood',
    'distress': 'Distress',
    'energy': 'Energy',
    'sleep': 'Sleep',
  };

  static PatientDashboardData fromDays(List<MindCheckDay> days) {
    final sorted = [...days]..sort((a, b) => a.date.compareTo(b.date));
    if (sorted.isEmpty) {
      return PatientDashboardData(
        weekLabels: const [],
        questionnaireByWeek: const {},
        emaByWeek: const {},
        gameAccuracyByWeek: const [],
        gameReactionByWeek: const [],
        journalPositiveByWeek: const [],
        journalNegativeByWeek: const [],
        questionnaireCount: 0,
        emaCount: 0,
        journalCount: 0,
        gamesCount: 0,
        daysSinceStart: 0,
      );
    }

    final startDay = _dayNum(sorted.first.date);
    final endDay = _dayNum(sorted.last.date);
    final weekCount = ((endDay - startDay) ~/ 7) + 1;
    final labels = [for (var w = 0; w < weekCount; w++) 'Week ${w + 1}'];

    // Accumulators: metric -> per-week (sum, count).
    final qSum = <String, List<double>>{};
    final qCnt = <String, List<int>>{};
    final eSum = <String, List<double>>{};
    final eCnt = <String, List<int>>{};
    for (final label in _questionnaireFields.values) {
      qSum[label] = List.filled(weekCount, 0);
      qCnt[label] = List.filled(weekCount, 0);
    }
    for (final label in _emaKeys.values) {
      eSum[label] = List.filled(weekCount, 0);
      eCnt[label] = List.filled(weekCount, 0);
    }

    // Games and journal-emotion accumulators, per week.
    final gAccSum = List.filled(weekCount, 0.0);
    final gAccCnt = List.filled(weekCount, 0);
    final gRtSum = List.filled(weekCount, 0.0);
    final gRtCnt = List.filled(weekCount, 0);
    final jPos = List.filled(weekCount, 0);
    final jNeg = List.filled(weekCount, 0);

    var questionnaireCount = 0;
    var emaCount = 0;
    var journalCount = 0;
    var gamesCount = 0;

    for (final day in sorted) {
      final w = (_dayNum(day.date) - startDay) ~/ 7;

      day.questionnaires.forEach((name, value) {
        final label = _questionnaireFields[name];
        if (label == null) return;
        qSum[label]![w] += value.toDouble();
        qCnt[label]![w] += 1;
        questionnaireCount++;
      });

      day.ema.forEach((key, value) {
        final label = _emaKeys[key.toLowerCase()];
        if (label == null) return;
        eSum[label]![w] += value;
        eCnt[label]![w] += 1;
      });
      emaCount += day.emaEntries;
      journalCount += day.journals.length;

      for (final g in day.games) {
        gamesCount++;
        final acc = g.metrics['accuracy'];
        if (acc != null) {
          gAccSum[w] += acc.toDouble();
          gAccCnt[w] += 1;
        }
        final rt = g.metrics['averageReactionTime'] ??
            g.metrics['reaction_time'];
        if (rt != null) {
          gRtSum[w] += rt.toDouble();
          gRtCnt[w] += 1;
        }
      }

      for (final j in day.journals) {
        for (final raw in j.emotions) {
          final e = raw.trim().toLowerCase();
          if (_positiveEmotions.contains(e)) jPos[w]++;
          if (_negativeEmotions.contains(e)) jNeg[w]++;
        }
      }
    }

    Map<String, List<double?>> average(
      Map<String, List<double>> sum,
      Map<String, List<int>> cnt,
    ) {
      final out = <String, List<double?>>{};
      sum.forEach((label, sums) {
        out[label] = [
          for (var w = 0; w < weekCount; w++)
            cnt[label]![w] == 0 ? null : sums[w] / cnt[label]![w],
        ];
      });
      return out;
    }

    return PatientDashboardData(
      weekLabels: labels,
      questionnaireByWeek: average(qSum, qCnt),
      emaByWeek: average(eSum, eCnt),
      gameAccuracyByWeek: [
        for (var w = 0; w < weekCount; w++)
          gAccCnt[w] == 0 ? null : gAccSum[w] / gAccCnt[w],
      ],
      gameReactionByWeek: [
        for (var w = 0; w < weekCount; w++)
          gRtCnt[w] == 0 ? null : gRtSum[w] / gRtCnt[w],
      ],
      journalPositiveByWeek: jPos,
      journalNegativeByWeek: jNeg,
      questionnaireCount: questionnaireCount,
      emaCount: emaCount,
      journalCount: journalCount,
      gamesCount: gamesCount,
      daysSinceStart: (endDay - startDay) + 1,
    );
  }

  static int _dayNum(String date) {
    final p = date.split('-');
    if (p.length != 3) return 0;
    return DateTime(
          int.tryParse(p[0]) ?? 0,
          int.tryParse(p[1]) ?? 0,
          int.tryParse(p[2]) ?? 0,
        ).millisecondsSinceEpoch ~/
        (1000 * 60 * 60 * 24);
  }
}
