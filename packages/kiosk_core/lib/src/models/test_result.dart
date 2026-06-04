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
      completedAt: null,
    );
  }

  Map<String, dynamic> toMap() => {
        'testId': testId,
        'metrics': metrics,
      };
}
