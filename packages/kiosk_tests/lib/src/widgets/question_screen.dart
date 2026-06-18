import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import 'test_shell.dart';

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
    this.initialSelectedIndex,
    this.onAnswer,
    this.onBack,
  });

  final String title;
  final String prompt;
  final String itemLabel;
  final List<String> options;
  final int questionIndex;
  final int totalQuestions;
  final double? progress;
  final int? initialSelectedIndex;
  final ValueChanged<QuestionAnswer>? onAnswer;
  final VoidCallback? onBack;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  late final DateTime _shownAt;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _shownAt = DateTime.now();
    _selectedIndex = widget.initialSelectedIndex;
  }

  void _select(int value) {
    final elapsed = DateTime.now().difference(_shownAt).inMilliseconds;
    final answer = QuestionAnswer(value: value, responseTimeMs: elapsed);
    if (widget.onAnswer != null) {
      widget.onAnswer!(answer);
    } else {
      Navigator.of(context).pop(answer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;

    return TestShell(
      title: widget.title,
      progress: widget.progress ??
          widget.questionIndex / widget.totalQuestions,
      showBack: widget.onBack != null,
      onBack: widget.onBack,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.questionProgress(widget.questionIndex, widget.totalQuestions),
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
                  final selected = _selectedIndex == i;
                  return Material(
                    color: selected
                        ? MindCheckColors.accent.withValues(alpha: 0.2)
                        : MindCheckColors.surface,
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
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? MindCheckColors.accent
                                : MindCheckColors.textPrimary,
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
