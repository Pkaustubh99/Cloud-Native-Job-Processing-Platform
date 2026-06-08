import 'package:flutter/material.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

class QuestionAnswer {
  const QuestionAnswer({required this.value, required this.responseTimeMs});

  final int value;
  final int responseTimeMs;
}

/// MindCheck-styled question screen with selectable option buttons.
class QuestionScreen extends StatefulWidget {
  const QuestionScreen({
    super.key,
    required this.title,
    required this.prompt,
    required this.itemLabel,
    required this.options,
    required this.questionIndex,
    required this.totalQuestions,
    this.progress,
  });

  final String title;
  final String prompt;
  final String itemLabel;
  final List<String> options;
  final int questionIndex;
  final int totalQuestions;
  final double? progress;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  late final DateTime _shownAt;

  @override
  void initState() {
    super.initState();
    _shownAt = DateTime.now();
  }

  void _select(int value) {
    final elapsed = DateTime.now().difference(_shownAt).inMilliseconds;
    Navigator.of(context).pop(
      QuestionAnswer(value: value, responseTimeMs: elapsed),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MindCheckScaffold(
      title: widget.title,
      progress: widget.progress ??
          widget.questionIndex / widget.totalQuestions,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Question ${widget.questionIndex} of ${widget.totalQuestions}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: MindCheckColors.textPrimary.withValues(alpha: 0.8),
                  ),
            ),
            const SizedBox(height: 16),
            Text(widget.prompt, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            MindCheckCard(
              child: Text(
                widget.itemLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: widget.options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  return Material(
                    color: MindCheckColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => _select(i),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        child: Text(
                          widget.options[i],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: MindCheckColors.textPrimary,
                          ),
                        ),
                      ),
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
