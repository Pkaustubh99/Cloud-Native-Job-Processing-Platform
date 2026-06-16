import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

class Ghq28Test implements KioskTest {
  @override
  String get id => TestIds.ghq28;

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
      title: l10n.ghq28Title,
      prompt: l10n.ghq28Prompt,
      itemLabels: l10n.ghq28Items,
      optionLabels: l10n.ghq12Options,
      scoreFromValues: calculateGhq28LikertScore,
      severityBandForScore: ghq28SeverityLabel,
    );
    return TestRunResult(testId: id, metrics: metrics);
  }
}
