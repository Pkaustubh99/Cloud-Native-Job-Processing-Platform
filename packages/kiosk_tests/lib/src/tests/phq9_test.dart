import 'package:kiosk_core/kiosk_core.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

/// PHQ-9 depression screening (9 items, 0–3 Likert).
class Phq9Test implements KioskTest {
  @override
  String get id => TestIds.phq9;

  @override
  String get displayName => 'PHQ-9';

  @override
  bool get isActive => true;

  static const _itemLabelsEn = [
    'Little interest or pleasure in doing things',
    'Feeling down, depressed, or hopeless',
    'Trouble falling or staying asleep, or sleeping too much',
    'Feeling tired or having little energy',
    'Poor appetite or overeating',
    'Feeling bad about yourself or that you are a failure',
    'Trouble concentrating on things',
    'Moving or speaking slowly / being fidgety or restless',
    'Thoughts that you would be better off dead or of hurting yourself',
  ];

  @override
  Future<TestRunResult> run(TestContext context) async {
    final l10n = context.l10n;
    final labels = context.locale.languageCode == 'hi'
        ? _itemLabelsEn // TODO: Hindi item text when provided
        : _itemLabelsEn;

    final metrics = await runLikertQuestionnaire(
      navigatorContext: context.navigatorContext,
      title: l10n.phq9Title,
      prompt: l10n.phq9Prompt,
      itemLabels: labels,
      severityBandForScore: phq9SeverityBand,
    );

    return TestRunResult(testId: id, metrics: metrics);
  }
}
