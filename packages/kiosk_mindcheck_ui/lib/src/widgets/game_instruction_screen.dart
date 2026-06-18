import 'package:flutter/material.dart';

import '../mindcheck_colors.dart';
import 'mindcheck_badge.dart';
import 'mindcheck_card.dart';
import 'mindcheck_primary_button.dart';

/// MindCheck-style game intro (matches PWA instruction screens).
class GameInstructionScreen extends StatelessWidget {
  const GameInstructionScreen({
    super.key,
    required this.badgeLabel,
    required this.title,
    required this.instructions,
    required this.onStart,
    required this.startButtonLabel,
    this.badgeIcon,
    this.demo,
    this.subtitle,
    this.exitTestLabel,
    this.onExitTest,
  });

  final String badgeLabel;
  final String title;
  final String instructions;
  final String startButtonLabel;
  final String? subtitle;
  final VoidCallback onStart;
  final IconData? badgeIcon;
  final Widget? demo;
  final String? exitTestLabel;
  final VoidCallback? onExitTest;

  @override
  Widget build(BuildContext context) {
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
                  if (onExitTest != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onExitTest,
                        child: Text(
                          exitTestLabel ?? 'Exit',
                          style: TextStyle(
                            color: MindCheckColors.textPrimary
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ),
                  MindCheckBadge(label: badgeLabel, icon: badgeIcon),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  if (demo != null) ...[
                    const SizedBox(height: 24),
                    demo!,
                  ],
                  const SizedBox(height: 24),
                  MindCheckCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          instructions,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                              color: MindCheckColors.textPrimary
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  MindCheckPrimaryButton(
                    label: startButtonLabel,
                    icon: Icons.arrow_forward,
                    onPressed: onStart,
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
