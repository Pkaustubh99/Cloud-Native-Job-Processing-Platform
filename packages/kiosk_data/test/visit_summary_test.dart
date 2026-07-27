import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:test/test.dart';

void main() {
  final patient = Participant(
    id: '9990001111',
    clientId: 'c1',
    name: 'John Doe',
    age: 27,
    gender: 'Male',
  );

  MindCheckDay day(String date,
      {List<List<String>> journals = const [],
      double? mood,
      int emaEntries = 0}) {
    final d = MindCheckDay(date: date);
    for (final emotions in journals) {
      d.journals.add(MindCheckJournal(text: 'x', emotions: emotions));
    }
    if (mood != null) d.ema['mood'] = mood;
    d.emaEntries = emaEntries;
    return d;
  }

  test('empty activity produces a "no activity" summary, no crash', () {
    final s = VisitSummaryBuilder.build(participant: patient, days: const []);
    expect(s.journalCount, 0);
    expect(s.summaryText, contains('No MindCheck activity'));
    expect(s.positivePercent, isNull);
  });

  test('counts journals, check-ins and names the patient', () {
    final s = VisitSummaryBuilder.build(participant: patient, days: [
      day('2026-07-01', journals: [
        ['calm']
      ], mood: 7, emaEntries: 1),
      day('2026-07-02', journals: [
        ['happy']
      ], mood: 6, emaEntries: 1),
    ]);
    expect(s.journalCount, 2);
    expect(s.emaCount, 2);
    expect(s.summaryText, contains('John Doe'));
    expect(s.summaryText, contains('aged 27'));
  });

  test('mostly-positive tone when positive emotions dominate', () {
    final s = VisitSummaryBuilder.build(participant: patient, days: [
      day('2026-07-01', journals: [
        ['happy'],
        ['calm'],
        ['grateful']
      ]),
      day('2026-07-02', journals: [
        ['sad']
      ]),
    ]);
    expect(s.positivePercent, 75); // 3 of 4
    expect(s.emotionalTone, 'mostly positive');
  });

  test('mostly-negative tone when negative emotions dominate', () {
    final s = VisitSummaryBuilder.build(participant: patient, days: [
      day('2026-07-01', journals: [
        ['anxious'],
        ['sad'],
        ['stressed']
      ]),
      day('2026-07-02', journals: [
        ['happy']
      ]),
    ]);
    expect(s.positivePercent, 25);
    expect(s.emotionalTone, 'mostly negative');
  });

  test('detects improvement when negativity falls in the second half', () {
    final s = VisitSummaryBuilder.build(participant: patient, days: [
      day('2026-07-01', journals: [
        ['anxious'],
        ['sad']
      ]),
      day('2026-07-02', journals: [
        ['anxious']
      ]),
      day('2026-07-05', journals: [
        ['calm'],
        ['happy']
      ]),
      day('2026-07-06', journals: [
        ['grateful']
      ]),
    ]);
    expect(s.summaryText, contains('decreased'));
    // window spans Jul 1 → Jul 6 = 6 days
    expect(s.windowDays, 6);
  });

  test('averages mood across days and describes the level', () {
    final s = VisitSummaryBuilder.build(participant: patient, days: [
      day('2026-07-01', mood: 8, emaEntries: 1),
      day('2026-07-02', mood: 6, emaEntries: 1),
    ]);
    expect(s.moodAvg, closeTo(7.0, 1e-9));
    expect(s.summaryText, contains('good'));
  });
}
