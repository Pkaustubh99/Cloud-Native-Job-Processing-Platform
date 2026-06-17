import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

class Dast10Test implements KioskTest {
  @override
  String get id => TestIds.dast10;

  @override
  String get displayName => TestIds.displayName(id);

  @override
  bool get isActive => true;

  @override
  Future<TestRunResult> run(TestContext context) async {
    final l10n = context.l10n;
    final metrics = await runQuestionnaire(
      navigatorContext: context.navigatorContext,
      locale: context.locale,
      l10n: l10n,
      title: l10n.dast10Title,
      prompt: l10n.dast10Prompt,
      itemLabels: l10n.dast10Items,
      optionLabels: l10n.yesNoOptions,
      scoreFromValues: calculateDast10Score,
      severityBandForScore: dast10SeverityLabel,
    );
    return TestRunResult(testId: id, metrics: metrics);
  }
}
