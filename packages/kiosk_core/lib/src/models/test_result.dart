class TestResultRecord {
  const TestResultRecord({
    required this.testId,
    required this.metrics,
    this.completedAt,
  });

  final String testId;
  final Map<String, dynamic> metrics;
  final DateTime? completedAt;

  factory TestResultRecord.fromMap(Map<String, dynamic> data) {
    return TestResultRecord(
      testId: data['testId'] as String? ?? '',
      metrics: Map<String, dynamic>.from(
        data['metrics'] as Map? ?? {},
      ),
      completedAt: _parseDate(data['collectedAt'] ?? data['completedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'testId': testId,
        'metrics': metrics,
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
