import 'package:flutter/material.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/test_exit.dart';

typedef GameBuilder = Widget Function();

Future<TestRunResult> runGameTest({
  required TestContext context,
  required String testId,
  required GameBuilder buildGame,
}) async {
  final startedAt = DateTime.now();
  final metrics = await Navigator.of(context.navigatorContext)
      .push<Map<String, dynamic>>(
    MaterialPageRoute(
      // Block the Android system back button/gesture so an in-progress game
      // cannot be silently discarded (which would skip saving its result).
      // The only way out is the explicit "Exit test" action, which pops null.
      builder: (_) => PopScope(
        canPop: false,
        child: Localizations.override(
          context: context.navigatorContext,
          locale: context.locale,
          child: buildGame(),
        ),
      ),
    ),
  );
  if (metrics == null) {
    throw TestSkippedException(testId);
  }
  return TestRunResult(
    testId: testId,
    metrics: {
      ...metrics,
      'totalDurationMs': DateTime.now().difference(startedAt).inMilliseconds,
    },
  );
}
