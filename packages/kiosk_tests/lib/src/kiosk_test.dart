import 'test_context.dart';

/// Result payload written to Firestore under session results.
class TestRunResult {
  const TestRunResult({
    required this.testId,
    required this.metrics,
  });

  final String testId;
  final Map<String, dynamic> metrics;
}

/// Contract for each built-in test module.
abstract class KioskTest {
  String get id;
  String get displayName;
  bool get isActive;

  /// Runs the test UI sequentially inside [context.navigatorContext].
  Future<TestRunResult> run(TestContext context);
}
