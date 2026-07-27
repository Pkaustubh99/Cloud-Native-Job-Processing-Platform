import 'package:kiosk_data/kiosk_data.dart';
import 'package:test/test.dart';

void main() {
  MindCheckDay day(String date,
      {Map<String, num> q = const {},
      Map<String, double> ema = const {},
      int emaEntries = 0,
      int journals = 0,
      List<List<String>> journalEmotions = const [],
      List<Map<String, num>> games = const []}) {
    final d = MindCheckDay(date: date);
    q.forEach((k, v) => d.questionnaires[k] = v);
    ema.forEach((k, v) => d.ema[k] = v);
    d.emaEntries = emaEntries;
    for (var i = 0; i < journals; i++) {
      d.journals.add(MindCheckJournal(text: 'x', emotions: const []));
    }
    for (final em in journalEmotions) {
      d.journals.add(MindCheckJournal(text: 'x', emotions: em));
    }
    for (final m in games) {
      d.games.add(MindCheckGame(type: 'memory', metrics: m));
    }
    return d;
  }

  test('empty input yields empty dashboard', () {
    final d = PatientDashboardData.fromDays(const []);
    expect(d.isEmpty, isTrue);
    expect(d.weekLabels, isEmpty);
  });

  test('buckets days into 7-day weeks from the first activity', () {
    final d = PatientDashboardData.fromDays([
      day('2026-07-01', ema: {'mood': 6}, emaEntries: 1),
      day('2026-07-03', ema: {'mood': 8}, emaEntries: 1), // still week 1
      day('2026-07-10', ema: {'mood': 4}, emaEntries: 1), // week 2
    ]);
    expect(d.weekLabels, ['Week 1', 'Week 2']);
    // week1 mood avg = (6+8)/2 = 7, week2 = 4
    expect(d.emaByWeek['Mood']![0], closeTo(7.0, 1e-9));
    expect(d.emaByWeek['Mood']![1], closeTo(4.0, 1e-9));
    expect(d.emaCount, 3);
  });

  test('averages questionnaire scores per week and counts them', () {
    final d = PatientDashboardData.fromDays([
      day('2026-07-01', q: {'PHQ-9': 10, 'GAD-7': 8}),
      day('2026-07-02', q: {'PHQ-9': 6}),
    ]);
    expect(d.questionnaireByWeek['PHQ-9']![0], closeTo(8.0, 1e-9)); // (10+6)/2
    expect(d.questionnaireByWeek['GAD-7']![0], closeTo(8.0, 1e-9));
    expect(d.questionnaireCount, 3); // 2 PHQ-9 + 1 GAD-7
  });

  test('a week with no data for a metric is null (chart gap)', () {
    final d = PatientDashboardData.fromDays([
      day('2026-07-01', q: {'PHQ-9': 10}),
      day('2026-07-10', ema: {'mood': 5}, emaEntries: 1), // week 2, no PHQ-9
    ]);
    expect(d.questionnaireByWeek['PHQ-9']![0], 10);
    expect(d.questionnaireByWeek['PHQ-9']![1], isNull);
  });

  test('rolls up games accuracy and count per week', () {
    final d = PatientDashboardData.fromDays([
      day('2026-07-01', games: [
        {'accuracy': 50, 'averageReactionTime': 900},
        {'accuracy': 60, 'averageReactionTime': 800},
      ]),
      day('2026-07-10', games: [
        {'accuracy': 80, 'averageReactionTime': 600},
      ]),
    ]);
    expect(d.gamesCount, 3);
    expect(d.gameAccuracyByWeek[0], closeTo(55.0, 1e-9)); // (50+60)/2
    expect(d.gameAccuracyByWeek[1], closeTo(80.0, 1e-9));
    expect(d.gameReactionByWeek[0], closeTo(850.0, 1e-9));
  });

  test('counts positive vs negative journal emotions per week', () {
    final d = PatientDashboardData.fromDays([
      day('2026-07-01', journalEmotions: [
        ['anxious'],
        ['sad', 'stressed']
      ]),
      day('2026-07-10', journalEmotions: [
        ['calm', 'happy']
      ]),
    ]);
    expect(d.journalNegativeByWeek[0], 3); // anxious, sad, stressed
    expect(d.journalPositiveByWeek[0], 0);
    expect(d.journalPositiveByWeek[1], 2); // calm, happy
    expect(d.journalCount, 3);
  });
}
