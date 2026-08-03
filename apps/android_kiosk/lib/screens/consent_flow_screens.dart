import 'package:flutter/material.dart';
import 'package:kiosk_l10n/gen_l10n/kiosk_localizations.dart';

/// Consent screens 1–4 for first-time participants.
class ConsentFlowScreens extends StatefulWidget {
  const ConsentFlowScreens({
    super.key,
    required this.l10n,
    required this.onCompleted,
    required this.onExit,
  });

  final KioskLocalizations l10n;
  final void Function(bool researchAccepted) onCompleted;
  final VoidCallback onExit;

  @override
  State<ConsentFlowScreens> createState() => _ConsentFlowScreensState();
}

class _ConsentFlowScreensState extends State<ConsentFlowScreens> {
  var _screen = 0;
  bool? _researchAccepted;

  KioskLocalizations get l10n => widget.l10n;

  double _fontScale(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    // Slightly larger than Material defaults for kiosk readability.
    return (shortestSide / 360).clamp(1.15, 1.5);
  }

  TextStyle _bodyStyle(BuildContext context) {
    final scale = _fontScale(context);
    final base = Theme.of(context).textTheme.bodyLarge;
    final size = (base?.fontSize ?? 16) * scale;
    return (base ?? const TextStyle()).copyWith(
      fontSize: size,
      height: 1.35,
    );
  }

  TextStyle _emphasisStyle(BuildContext context) {
    return _bodyStyle(context).copyWith(fontWeight: FontWeight.w600);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_screen) {
      0 => _welcomeScreen(),
      1 => _beforeScreen(),
      2 => _researchScreen(),
      _ => _readyScreen(),
    };
  }

  Widget _welcomeScreen() {
    final bodyStyle = _bodyStyle(context);
    final emphasisStyle = _emphasisStyle(context);
    return _consentCard(
      title: l10n.consentWelcomeTitle,
      children: [
        Text(l10n.consentWelcomeIntro, style: bodyStyle),
        const SizedBox(height: 8),
        Text(l10n.consentWelcomeDuration, style: bodyStyle),
        const SizedBox(height: 16),
        Text(
          l10n.consentWelcomeIncludesTitle,
          style: emphasisStyle,
        ),
        const SizedBox(height: 8),
        _bullet(l10n.consentWelcomeIncludesMood),
        _bullet(l10n.consentWelcomeIncludesTasks),
        _bullet(l10n.consentWelcomeIncludesWritten),
        const SizedBox(height: 16),
        Text(l10n.consentWelcomeDisclaimer, style: bodyStyle),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onExit,
                child: Text(l10n.exitLabel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => setState(() => _screen = 1),
                child: Text(l10n.continueLabel),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _beforeScreen() {
    final bodyStyle = _bodyStyle(context);
    final emphasisStyle = _emphasisStyle(context);
    return _consentCard(
      title: l10n.consentBeforeTitle,
      children: [
        Text(
          l10n.consentBeforeRemember,
          style: emphasisStyle,
        ),
        const SizedBox(height: 8),
        _bullet(l10n.consentBeforeVoluntary),
        _bullet(l10n.consentBeforeSkip),
        _bullet(l10n.consentBeforeStop),
        _bullet(l10n.consentBeforeNoAffectCare),
        _bullet(l10n.consentBeforePersonal),
        _bullet(l10n.consentBeforeShared),
        const SizedBox(height: 16),
        Text(l10n.consentBeforeAskStaff, style: bodyStyle),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onExit,
                child: Text(l10n.exitLabel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => setState(() => _screen = 2),
                child: Text(l10n.continueLabel),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _researchScreen() {
    final bodyStyle = _bodyStyle(context);
    return _consentCard(
      title: l10n.consentResearchTitle,
      children: [
        Text(l10n.consentResearchBody, style: bodyStyle),
        const SizedBox(height: 12),
        Text(l10n.consentResearchAnonymized, style: bodyStyle),
        const SizedBox(height: 12),
        Text(l10n.consentResearchNoAffect, style: bodyStyle),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            setState(() {
              _researchAccepted = true;
              _screen = 3;
            });
          },
          child: Text(l10n.consentResearchYes),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () {
            setState(() {
              _researchAccepted = false;
              _screen = 3;
            });
          },
          child: Text(l10n.consentResearchNo),
        ),
      ],
    );
  }

  Widget _readyScreen() {
    final emphasisStyle = _emphasisStyle(context);
    return _consentCard(
      title: l10n.consentReadyTitle,
      children: [
        Text(
          l10n.consentReadyConfirm,
          style: emphasisStyle,
        ),
        const SizedBox(height: 8),
        _bullet(l10n.consentReadyPurpose),
        _bullet(l10n.consentReadyVoluntary),
        _bullet(l10n.consentReadySkipStop),
        _bullet(l10n.consentReadyShared),
        _bullet(l10n.consentReadyResearchChoice),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => widget.onCompleted(_researchAccepted ?? false),
          child: Text(l10n.startAssessment),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.consentRecordedFooter,
          style: _bodyStyle(context).copyWith(
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _consentCard({
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final scale = _fontScale(context);
    final titleBase = theme.textTheme.headlineSmall;
    final titleStyle = (titleBase ?? const TextStyle()).copyWith(
      fontSize: (titleBase?.fontSize ?? 24) * scale,
      fontWeight: FontWeight.w700,
      height: 1.2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: titleStyle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ...children,
      ],
    );
  }

  Widget _bullet(String text) {
    final bodyStyle = _bodyStyle(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('✓  ', style: bodyStyle),
          Expanded(child: Text(text, style: bodyStyle)),
        ],
      ),
    );
  }
}
