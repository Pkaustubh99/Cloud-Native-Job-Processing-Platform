import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

class Ghq12Test implements KioskTest {
  @override
  String get id => TestIds.ghq12;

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
      title: l10n.ghq12Title,
      prompt: l10n.ghq12Prompt,
      itemLabels: l10n.ghq12Items,
      optionLabels: l10n.ghq12Options,
      scoreFromValues: calculateGhq12CaseScore,
      severityBandForScore: ghq12SeverityLabel,
    );

    final items = metrics['items'] as List<dynamic>? ?? [];
    final rawValues = [
      for (final item in items)
        if (item is Map && item['value'] is int) item['value'] as int,
    ];
    if (rawValues.length == 12) {
      metrics['likertTotalScore'] = calculateGhq12LikertScore(rawValues);
    }

    return TestRunResult(testId: id, metrics: metrics);
  }
}
