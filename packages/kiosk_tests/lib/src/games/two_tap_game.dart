import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import 'game_instruction_demos.dart';
import 'game_widgets.dart';
import '../widgets/test_exit.dart';
import '../widgets/test_shell.dart';

const _blockDuration = Duration(minutes: 2);
const _accuracyTolerance = 0.33;

enum _TwoTapPhase { intro, running, summary }

/// Tap once after every two breaths; focus = taps within ±33% of mean interval.
class TwoTapGame extends StatefulWidget {
  const TwoTapGame({super.key});

  @override
  State<TwoTapGame> createState() => _TwoTapGameState();
}

class _TwoTapGameState extends State<TwoTapGame> {
  _TwoTapPhase _phase = _TwoTapPhase.intro;
  final _tapTimes = <DateTime>[];
  Timer? _blockTimer;
  var _secondsLeft = _blockDuration.inSeconds;
  DateTime? _blockStartedAt;

  @override
  void dispose() {
    _blockTimer?.cancel();
    super.dispose();
  }

  List<int> _tapIntervalsMs() {
    if (_tapTimes.length < 2) return [];
    return [
      for (var i = 1; i < _tapTimes.length; i++)
        _tapTimes[i].difference(_tapTimes[i - 1]).inMilliseconds,
    ];
  }

  int _focusForTaps() {
    final intervals = _tapIntervalsMs();
    if (intervals.isEmpty) return 0;
    final avg = intervals.reduce((a, b) => a + b) / intervals.length;
    final accurate = intervals.where((gap) {
      return (gap - avg).abs() <= avg * _accuracyTolerance;
    }).length;
    return ((accurate / intervals.length) * 100).round();
  }

  void _beginBlock() {
    _tapTimes.clear();
    _blockStartedAt = DateTime.now();
    _secondsLeft = _blockDuration.inSeconds;
    setState(() => _phase = _TwoTapPhase.running);
    _blockTimer?.cancel();
    _blockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      final elapsed = DateTime.now().difference(_blockStartedAt!);
      final left = _blockDuration - elapsed;
      if (left <= Duration.zero) {
        t.cancel();
        unawaited(_finishBlock());
        return;
      }
      setState(() => _secondsLeft = left.inSeconds);
    });
  }

  void _tap() {
    if (_phase != _TwoTapPhase.running) return;
    setState(() => _tapTimes.add(DateTime.now()));
  }

  Future<void> _finishBlock() async {
    await HapticFeedback.vibrate();
    await SystemSound.play(SystemSoundType.alert);
    if (!mounted) return;
    setState(() => _phase = _TwoTapPhase.summary);
  }

  Map<String, dynamic> _metrics() {
    final intervals = _tapIntervalsMs();
    final focus = _focusForTaps();
    final avgRt = intervals.isEmpty
        ? 0
        : (intervals.reduce((a, b) => a + b) / intervals.length).round();
    return {
      'totalBlocks': 1,
      'focusScore': focus,
      'totalTaps': _tapTimes.length,
      'averageReactionTime': avgRt,
      'tapIntervalsMs': intervals,
    };
  }

  List<GameInstructionStep> _instructionSteps(KioskLocalizations l10n) {
    return [
      GameInstructionStep(
        title: l10n.twoTapStep1Title,
        description: l10n.twoTapStep1Desc,
        demo: const TwoTapAnimatedDemo(),
      ),
      GameInstructionStep(
        title: l10n.twoTapStep2Title,
        description: l10n.twoTapStep2Desc,
        demo: const TwoTapAnimatedDemo(),
      ),
      GameInstructionStep(
        title: l10n.twoTapStep3Title,
        description: l10n.twoTapStep3Desc,
        demo: MindCheckCard(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '2:00',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(l10n.twoTapTapAnywhere),
            ],
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;

    if (_phase == _TwoTapPhase.intro) {
      return GameStepInstructionScreen(
        badgeLabel: l10n.twoTapBadge,
        badgeIcon: Icons.self_improvement,
        title: l10n.twoTapTitle,
        subtitle: l10n.twoTapTapAnywhere,
        steps: _instructionSteps(l10n),
        startButtonLabel: l10n.gameStartChallenge,
        onStart: _beginBlock,
        exitTestLabel: l10n.exitTest,
        onExitTest: () => requestTestExit(context),
      );
    }

    if (_phase == _TwoTapPhase.summary) {
      final focus = _metrics()['focusScore'] as int;
      return TestShell(
        showExitTest: false,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.twoTapFocusScore(focus),
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GameAccuracyBar(accuracyPercent: focus),
                const SizedBox(height: 24),
                MindCheckPrimaryButton(
                  label: l10n.finish,
                  icon: Icons.check,
                  onPressed: () => Navigator.of(context).pop(_metrics()),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return TestShell(
      title: l10n.twoTapGameTitle,
      progress: 1 - (_secondsLeft / _blockDuration.inSeconds),
      trailing: Text(
        l10n.twoTapTapsRecorded(_tapTimes.length),
        style: TextStyle(
          color: MindCheckColors.textPrimary.withValues(alpha: 0.7),
        ),
      ),
      body: GestureDetector(
        onTap: _tap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.twoTapTapAnywhere,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.twoTapTapHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 32),
                MindCheckCard(
                  child: Column(
                    children: [
                      Text(
                        '${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.twoTapTapsRecorded(_tapTimes.length)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.twoTapEyesClosed,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: MindCheckColors.textPrimary.withValues(alpha: 0.7),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
