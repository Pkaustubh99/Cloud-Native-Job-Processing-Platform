import 'package:kiosk_data/kiosk_data.dart';
import 'package:test/test.dart';

/// Real MindCheck writes several date shapes. Any that fail to parse would drop
/// the entry from the clinician's view silently, so each is pinned here.
void main() {
  String? dateOf(String id, Map<String, dynamic> data) =>
      MindCheckRepository.debugDateOf(id, data);

  test('ISO date from EMA documents', () {
    expect(dateOf('2026-07-01-morning', {'date': '2026-07-01'}), '2026-07-01');
  });

  test('human-readable date from journal documents', () {
    // The shape that was silently dropping real entries.
    expect(dateOf('1784553661957-b6c7lfq4b', {'date': 'Jul 20, 2026'}),
        '2026-07-20');
  });

  test('day-first and full month names', () {
    expect(dateOf('x', {'date': '20 Jul 2026'}), '2026-07-20');
    expect(dateOf('x', {'date': 'July 5, 2026'}), '2026-07-05');
  });

  test('falls back to an ISO prefix in the document id', () {
    expect(dateOf('2026-07-01-attention', const {}), '2026-07-01');
  });

  test('falls back to an epoch-millis prefix in the document id', () {
    final ms = DateTime(2026, 7, 20).millisecondsSinceEpoch;
    expect(dateOf('$ms-abc', const {}), '2026-07-20');
  });

  test('returns null when there is genuinely no date', () {
    expect(dateOf('abc-def', const {}), isNull);
  });
}
