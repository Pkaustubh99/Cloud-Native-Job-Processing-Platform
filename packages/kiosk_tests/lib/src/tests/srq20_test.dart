import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

class Srq20Test implements KioskTest {
  @override
  String get id => TestIds.srq20;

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
      title: l10n.srq20Title,
      prompt: l10n.srq20Prompt,
      itemLabels: l10n.srq20Items,
      optionLabels: l10n.yesNoOptions,
      scoreFromValues: calculateSrq20Score,
      severityBandForScore: srq20SeverityLabel,
    );
    return TestRunResult(testId: id, metrics: metrics);
  }
}
