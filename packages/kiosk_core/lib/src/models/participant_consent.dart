class ConsentRecord {
  const ConsentRecord({
    required this.accepted,
    this.version = '',
    this.recordedAt,
    this.optedOutAt,
  });

  final bool accepted;
  final String version;
  final DateTime? recordedAt;
  final DateTime? optedOutAt;

  bool get isRecorded => recordedAt != null;

  factory ConsentRecord.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const ConsentRecord(accepted: false);
    return ConsentRecord(
      accepted: data['accepted'] as bool? ?? false,
      version: data['version'] as String? ?? '',
      recordedAt: _parseDate(data['recordedAt']),
      optedOutAt: _parseDate(data['optedOutAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'accepted': accepted,
        'version': version,
        if (recordedAt != null) 'recordedAt': recordedAt,
        if (optedOutAt != null) 'optedOutAt': optedOutAt,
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
