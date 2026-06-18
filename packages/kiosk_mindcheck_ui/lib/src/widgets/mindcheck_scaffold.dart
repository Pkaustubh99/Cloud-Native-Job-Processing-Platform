import 'package:flutter/material.dart';

import '../mindcheck_colors.dart';

class MindCheckScaffold extends StatelessWidget {
  const MindCheckScaffold({
    super.key,
    required this.body,
    this.title,
    this.trailing,
    this.showBack = false,
    this.onBack,
    this.progress,
    this.exitTestLabel,
    this.onExitTest,
  });

  final Widget body;
  final String? title;
  final Widget? trailing;
  final bool showBack;
  final VoidCallback? onBack;
  final double? progress;
  final String? exitTestLabel;
  final VoidCallback? onExitTest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MindCheckColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (title != null ||
                showBack ||
                progress != null ||
                trailing != null ||
                onExitTest != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (showBack)
                          IconButton(
                            onPressed: onBack ?? () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back),
                            color: MindCheckColors.textPrimary,
                          ),
                        if (title != null)
                          Expanded(
                            child: Text(
                              title!,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          )
                        else if (trailing != null || onExitTest != null)
                          const Spacer(),
                        if (trailing != null || onExitTest != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (trailing != null) trailing!,
                              if (onExitTest != null)
                                TextButton(
                                  onPressed: onExitTest,
                                  child: Text(
                                    exitTestLabel ?? 'Exit',
                                    style: TextStyle(
                                      color: MindCheckColors.textPrimary
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 8),
                      MindCheckProgressBar(value: progress!),
                    ],
                  ],
                ),
              ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class MindCheckProgressBar extends StatelessWidget {
  const MindCheckProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 4,
        backgroundColor: Colors.white.withValues(alpha: 0.4),
        color: MindCheckColors.accent,
      ),
    );
  }
}
