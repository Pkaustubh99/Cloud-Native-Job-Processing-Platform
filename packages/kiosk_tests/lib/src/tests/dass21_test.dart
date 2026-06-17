import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

class Dass21Test implements KioskTest {
  @override
  String get id => TestIds.dass21;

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
      title: l10n.dass21Title,
      prompt: l10n.dass21Prompt,
      itemLabels: l10n.dass21Items,
      optionLabels: l10n.dass21Options,
    );

    final items = metrics['items'] as List<dynamic>? ?? [];
    final rawValues = [
      for (final item in items)
        if (item is Map && item['value'] is int) item['value'] as int,
    ];

    if (rawValues.length == 21) {
      final scores = calculateDass21Scores(rawValues);
      metrics['depressionScore'] = scores.depression;
      metrics['anxietyScore'] = scores.anxiety;
      metrics['stressScore'] = scores.stress;
      metrics['depressionSeverity'] = dass21DepressionSeverity(scores.depression);
      metrics['anxietySeverity'] = dass21AnxietySeverity(scores.anxiety);
      metrics['stressSeverity'] = dass21StressSeverity(scores.stress);
      metrics['totalScore'] =
          scores.depression + scores.anxiety + scores.stress;
    }

    return TestRunResult(testId: id, metrics: metrics);
  }
}
