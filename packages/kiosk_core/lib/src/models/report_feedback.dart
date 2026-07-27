/// One physician's feedback on whether a patient's report/prediction was useful,
/// captured after a visit. Aggregated in the admin dashboard to gauge whether the
/// reports are actually helping clinicians.
class ReportFeedback {
  const ReportFeedback({
    required this.id,
    required this.clientId,
    required this.physicianId,
    required this.participantId,
    required this.useful,
    this.note = '',
    this.createdAt,
  });

  final String id;
  final String clientId;
  final String physicianId;

  /// The patient the report was about (participant phone id).
  final String participantId;

  /// true = "useful", false = "not useful".
  final bool useful;

  /// Optional free-text the physician can add.
  final String note;
  final DateTime? createdAt;

  factory ReportFeedback.fromMap(String id, Map<String, dynamic> data) {
    return ReportFeedback(
      id: id,
      clientId: data['clientId'] as String? ?? '',
      physicianId: data['physicianId'] as String? ?? '',
      participantId: data['participantId'] as String? ?? '',
      useful: data['useful'] as bool? ?? false,
      note: data['note'] as String? ?? '',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    // Firestore Timestamp is converted in the data layer where needed.
    try {
      return (value as dynamic).toDate() as DateTime?;
    } catch (_) {
      return null;
    }
  }
}
