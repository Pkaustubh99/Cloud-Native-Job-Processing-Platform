import 'package:flutter/material.dart';
import 'package:kiosk_l10n/gen_l10n/kiosk_localizations.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_tests/kiosk_tests.dart';

typedef OnTestCompleted = Future<void> Function(TestRunResult result);

/// Runs enabled tests strictly in order; invokes [onTestCompleted] after each.
class SequentialTestRunner {
  Future<void> runSession({
    required BuildContext context,
    required Locale locale,
    required List<String> enabledTestIds,
    required OnTestCompleted onTestCompleted,
    KioskLocalizations? l10n,
  }) async {
    final labels = l10n ?? lookupKioskLocalizations(locale);
    final tests = TestRegistry.resolveOrdered(enabledTestIds);

    if (tests.isEmpty) {
      throw StateError(
        'No runnable tests for this session '
        '(configured: ${enabledTestIds.join(', ')}).',
      );
    }

    final testContext = TestContext(
      navigatorContext: context,
      locale: locale,
      l10n: labels,
    );

    for (final test in tests) {
      try {
        final result = await test.run(testContext);
        await onTestCompleted(result);
      } on TestSkippedException {
        // Participant exited this test; do not save and continue.
      }
    }
  }
}
