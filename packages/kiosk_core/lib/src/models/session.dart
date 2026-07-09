class KioskSession {
  const KioskSession({
    required this.id,
    required this.participantId,
    required this.physicianId,
    required this.clientId,
    required this.testIds,
    this.locale = 'en',
    this.note = '',
    this.startedAt,
    this.completedAt,
  });

  final String id;
  final String participantId;
  final String physicianId;
  final String clientId;
  final List<String> testIds;
  final String locale;
  final String note;
  final DateTime? startedAt;
  final DateTime? completedAt;

  factory KioskSession.fromMap(String id, Map<String, dynamic> data) {
    return KioskSession(
      id: id,
      participantId: data['participantId'] as String? ?? '',
      physicianId: data['physicianId'] as String? ?? '',
      clientId: data['clientId'] as String? ?? '',
      testIds: List<String>.from(data['testIds'] as List? ?? []),
      locale: data['locale'] as String? ?? 'en',
      note: data['note'] as String? ?? '',
      startedAt: _parseDate(data['startedAt']),
      completedAt: _parseDate(data['completedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'participantId': participantId,
        'physicianId': physicianId,
        'clientId': clientId,
        'testIds': testIds,
        'locale': locale,
        if (note.isNotEmpty) 'note': note,
      };

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final dynamic milliseconds = value.millisecondsSinceEpoch;
    if (milliseconds is int) {
      return DateTime.fromMillisecondsSinceEpoch(milliseconds);
    }
    return null;
  }
}
