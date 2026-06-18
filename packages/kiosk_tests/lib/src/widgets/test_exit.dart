import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

/// Thrown when the participant exits a test before completion.
/// The session runner should skip saving and continue with the next test.
class TestSkippedException implements Exception {
  const TestSkippedException([this.testId]);

  final String? testId;

  @override
  String toString() =>
      testId == null ? 'Test was skipped' : 'Test $testId was skipped';
}

/// Shows a confirmation dialog and pops the current test route without data.
Future<void> requestTestExit(BuildContext context) async {
  final l10n = KioskLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: MindCheckColors.surface,
      title: Text(
        l10n.exitTestTitle,
        style: const TextStyle(color: MindCheckColors.textPrimary),
      ),
      content: Text(
        l10n.exitTestMessage,
        style: TextStyle(
          color: MindCheckColors.textPrimary.withValues(alpha: 0.85),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            l10n.exitTestConfirm,
            style: const TextStyle(color: MindCheckColors.accent),
          ),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    Navigator.of(context).pop(null);
  }
}
