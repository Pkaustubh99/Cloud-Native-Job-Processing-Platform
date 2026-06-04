import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

class LikertAnswerResult {
  const LikertAnswerResult({required this.value, required this.responseTimeMs});

  final int value;
  final int responseTimeMs;
}

class LikertQuestionScreen extends StatefulWidget {
  const LikertQuestionScreen({
    super.key,
    required this.title,
    required this.prompt,
    required this.itemLabel,
    required this.questionIndex,
    required this.totalQuestions,
  });

  final String title;
  final String prompt;
  final String itemLabel;
  final int questionIndex;
  final int totalQuestions;

  @override
  State<LikertQuestionScreen> createState() => _LikertQuestionScreenState();
}

class _LikertQuestionScreenState extends State<LikertQuestionScreen> {
  late final DateTime _shownAt;

  @override
  void initState() {
    super.initState();
    _shownAt = DateTime.now();
  }

  void _select(int value) {
    final elapsed = DateTime.now().difference(_shownAt).inMilliseconds;
    Navigator.of(context).pop(
      LikertAnswerResult(value: value, responseTimeMs: elapsed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;
    final options = [
      (0, l10n.likertNotAtAll),
      (1, l10n.likertSeveralDays),
      (2, l10n.likertMoreThanHalf),
      (3, l10n.likertNearlyEveryDay),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.questionProgress(
                widget.questionIndex,
                widget.totalQuestions,
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(widget.prompt, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text(
              widget.itemLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final (value, label) = options[i];
                  return FilledButton(
                    onPressed: () => _select(value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(label, textAlign: TextAlign.center),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
