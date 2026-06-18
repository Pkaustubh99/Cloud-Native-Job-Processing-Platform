import 'package:flutter/material.dart';

import '../mindcheck_colors.dart';
import 'mindcheck_badge.dart';
import 'mindcheck_card.dart';
import 'mindcheck_primary_button.dart';

/// One step in a visual game tutorial (animated demo + text).
class GameInstructionStep {
  const GameInstructionStep({
    required this.title,
    required this.description,
    required this.demo,
  });

  final String title;
  final String description;
  final Widget demo;
}

/// Multi-step instruction flow with GIF-like animated demos per step.
class GameStepInstructionScreen extends StatefulWidget {
  const GameStepInstructionScreen({
    super.key,
    required this.badgeLabel,
    required this.title,
    required this.steps,
    required this.onStart,
    required this.startButtonLabel,
    this.badgeIcon,
    this.subtitle,
    this.exitTestLabel,
    this.onExitTest,
  });

  final String badgeLabel;
  final String title;
  final List<GameInstructionStep> steps;
  final String startButtonLabel;
  final String? subtitle;
  final VoidCallback onStart;
  final IconData? badgeIcon;
  final String? exitTestLabel;
  final VoidCallback? onExitTest;

  @override
  State<GameStepInstructionScreen> createState() =>
      _GameStepInstructionScreenState();
}

class _GameStepInstructionScreenState extends State<GameStepInstructionScreen> {
  final _pageController = PageController();
  var _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page >= widget.steps.length - 1;
    final step = widget.steps[_page];

    return Scaffold(
      backgroundColor: MindCheckColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Column(
                children: [
                  if (widget.onExitTest != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: widget.onExitTest,
                        child: Text(
                          widget.exitTestLabel ?? 'Exit',
                          style: TextStyle(
                            color: MindCheckColors.textPrimary
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ),
                  MindCheckBadge(
                    label: widget.badgeLabel,
                    icon: widget.badgeIcon,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.subtitle!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: MindCheckColors.textPrimary
                                .withValues(alpha: 0.75),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: widget.steps.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, i) => widget.steps[i].demo,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.steps.length; i++)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page
                                ? MindCheckColors.accent
                                : MindCheckColors.textPrimary
                                    .withValues(alpha: 0.25),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  MindCheckCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          step.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (_page > 0)
                        Expanded(
                          child: TextButton(
                            onPressed: () => _pageController.previousPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            ),
                            child: const Text('Back'),
                          ),
                        ),
                      Expanded(
                        flex: 2,
                        child: MindCheckPrimaryButton(
                          label: isLast
                              ? widget.startButtonLabel
                              : 'Next',
                          icon: isLast ? Icons.play_arrow : Icons.arrow_forward,
                          onPressed: () {
                            if (isLast) {
                              widget.onStart();
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
