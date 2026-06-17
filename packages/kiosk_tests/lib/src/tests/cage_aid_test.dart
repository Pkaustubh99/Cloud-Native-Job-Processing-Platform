import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

class CageAidTest implements KioskTest {
  @override
  String get id => TestIds.cageAid;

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
      title: l10n.cageAidTitle,
      prompt: l10n.cageAidPrompt,
      itemLabels: l10n.cageAidItems,
      optionLabels: l10n.yesNoOptions,
      scoreFromValues: calculateCageAidScore,
      severityBandForScore: cageAidSeverityLabel,
    );
    return TestRunResult(testId: id, metrics: metrics);
  }
}
