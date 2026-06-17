import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

class AuditTest implements KioskTest {
  @override
  String get id => TestIds.audit;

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
      title: l10n.auditTitle,
      prompt: l10n.auditPrompt,
      itemLabels: l10n.auditItems,
      optionLabels: l10n.auditFrequencyOptions,
      optionLabelsPerItem: l10n.auditOptionsPerItem,
      optionScoresPerItem: [
        auditFrequencyScores,
        auditFrequencyScores,
        auditFrequencyScores,
        auditFrequencyScores,
        auditFrequencyScores,
        auditFrequencyScores,
        auditFrequencyScores,
        auditFrequencyScores,
        auditConcernScores,
        auditConcernScores,
      ],
      shouldSkipItem: auditShouldSkipItem,
      scoreFromValues: calculateAuditScore,
      severityBandForScore: auditSeverityLabel,
    );
    return TestRunResult(testId: id, metrics: metrics);
  }
}
