import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import 'test_exit.dart';

/// MindCheck scaffold with a standard exit-test action for kiosk sessions.
class TestShell extends StatelessWidget {
  const TestShell({
    super.key,
    required this.body,
    this.title,
    this.trailing,
    this.showBack = false,
    this.onBack,
    this.progress,
    this.showExitTest = true,
  });

  final Widget body;
  final String? title;
  final Widget? trailing;
  final bool showBack;
  final VoidCallback? onBack;
  final double? progress;
  final bool showExitTest;

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;
    return MindCheckScaffold(
      title: title,
      body: body,
      trailing: trailing,
      showBack: showBack,
      onBack: onBack,
      progress: progress,
      exitTestLabel: l10n.exitTest,
      onExitTest: showExitTest ? () => requestTestExit(context) : null,
    );
  }
}
