import 'package:kiosk_core/kiosk_core.dart';

import '../kiosk_test.dart';
import '../test_context.dart';
import '../widgets/questionnaire_runner.dart';

/// GAD-7 anxiety screening (7 items, 0–3 Likert).
class Gad7Test implements KioskTest {
  @override
  String get id => TestIds.gad7;

  @override
  String get displayName => 'GAD-7';

  @override
  bool get isActive => true;

  static const _itemLabelsEn = [
    'Feeling nervous, anxious, or on edge',
    'Not being able to stop or control worrying',
    'Worrying too much about different things',
    'Trouble relaxing',
    'Being so restless that it is hard to sit still',
    'Becoming easily annoyed or irritable',
    'Feeling afraid, as if something awful might happen',
  ];

  @override
  Future<TestRunResult> run(TestContext context) async {
    final l10n = context.l10n;
    final labels = context.locale.languageCode == 'hi'
        ? _itemLabelsEn
        : _itemLabelsEn;

    final metrics = await runLikertQuestionnaire(
      navigatorContext: context.navigatorContext,
      title: l10n.gad7Title,
      prompt: l10n.gad7Prompt,
      itemLabels: labels,
      severityBandForScore: gad7SeverityBand,
    );

    return TestRunResult(testId: id, metrics: metrics);
  }
}
