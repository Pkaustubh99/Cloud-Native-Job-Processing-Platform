import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';

class TestContext {
  const TestContext({
    required this.navigatorContext,
    required this.locale,
    required this.l10n,
  });

  final BuildContext navigatorContext;
  final Locale locale;
  final KioskLocalizations l10n;
}
