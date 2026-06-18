import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import '../widgets/test_exit.dart';
import '../widgets/test_shell.dart';

const _totalTrials = 20;
const _stimulusDuration = Duration(milliseconds: 800);
const _interTrialInterval = Duration(milliseconds: 400);
const _goProbability = 0.8;

enum _StimulusType { go, noGo }

class _Trial {
  _Trial({
    required this.type,
    required this.responded,
    required this.correct,
    this.reactionTime,
  });

  final _StimulusType type;
  final bool responded;
  final bool correct;
  final int? reactionTime;
}

/// MindCheck Go/No-Go focus game.
class GoNoGoGame extends StatefulWidget {
  const GoNoGoGame({super.key});

  @override
  State<GoNoGoGame> createState() => _GoNoGoGameState();
}

class _GoNoGoGameState extends State<GoNoGoGame> {
  final _rng = Random();
  late final List<_StimulusType> _sequence;
  var _started = false;
  var _trial = 0;
  _StimulusType? _stimulus;
  final _trials = <_Trial>[];
  String? _feedback;
  DateTime? _stimulusShownAt;
  var _responded = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sequence = List.generate(
      _totalTrials,
      (_) => _rng.nextDouble() < _goProbability ? _StimulusType.go : _StimulusType.noGo,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Map<String, dynamic> _metrics() {
    final goTrials = _trials.where((t) => t.type == _StimulusType.go);
    final noGoTrials = _trials.where((t) => t.type == _StimulusType.noGo);
    final hits = goTrials.where((t) => t.responded && t.correct).length;
    final misses = goTrials.where((t) => !t.responded).length;
    final falseAlarms = noGoTrials.where((t) => t.responded).length;
    final correctRejections =
        noGoTrials.where((t) => !t.responded && t.correct).length;
    final rts = _trials
        .map((t) => t.reactionTime)
        .whereType<int>()
        .toList();
    final avgRt = rts.isEmpty
        ? 0
        : (rts.reduce((a, b) => a + b) / rts.length).round();
    final inhibition = noGoTrials.isEmpty
        ? 100
        : ((correctRejections / noGoTrials.length) * 100).round();

    return {
      'totalTrials': _totalTrials,
      'hits': hits,
      'misses': misses,
      'falseAlarms': falseAlarms,
      'correctRejections': correctRejections,
      'averageReactionTime': avgRt,
      'inhibitionScore': inhibition,
    };
  }

  void _begin() {
    setState(() => _started = true);
    _scheduleNext();
  }

  void _scheduleNext() {
    _timer?.cancel();
    if (_trial >= _totalTrials) {
      final m = _metrics();
      Navigator.of(context).pop(m);
      return;
    }
    _timer = Timer(_interTrialInterval, () {
      if (!mounted) return;
      setState(() {
        _stimulus = _sequence[_trial];
        _stimulusShownAt = DateTime.now();
        _responded = false;
        _feedback = null;
      });
      _timer = Timer(_stimulusDuration, () {
        if (!mounted || _responded) return;
        _recordTrial(responded: false);
      });
    });
  }

  void _recordTrial({required bool responded, int? reactionTime}) {
    final stim = _stimulus!;
    final correct = stim == _StimulusType.go ? responded : !responded;
    _trials.add(_Trial(
      type: stim,
      responded: responded,
      correct: correct,
      reactionTime: reactionTime,
    ));
    setState(() {
      _feedback = correct ? 'correct' : 'incorrect';
    });
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _stimulus = null;
        _trial++;
      });
      _scheduleNext();
    });
  }

  void _tap() {
    if (_stimulus == null || _responded) return;
    _responded = true;
    final rt = DateTime.now().difference(_stimulusShownAt!).inMilliseconds;
    final correct = _stimulus == _StimulusType.go;
    _recordTrial(responded: true, reactionTime: correct ? rt : rt);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;

    if (!_started) {
      return GameInstructionScreen(
        badgeLabel: l10n.goNoGoBadge,
        badgeIcon: Icons.bolt,
        title: l10n.goNoGoTitle,
        instructions: l10n.goNoGoInstructions,
        startButtonLabel: l10n.gameStartChallenge,
        demo: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _demoShape(circle: true, label: l10n.goNoGoTapDemo),
            const SizedBox(width: 24),
            _demoShape(circle: false, label: l10n.goNoGoWaitDemo),
          ],
        ),
        onStart: _begin,
        exitTestLabel: l10n.exitTest,
        onExitTest: () => requestTestExit(context),
      );
    }

    return TestShell(
      title: l10n.goNoGoGameTitle,
      progress: (_trial + 1) / _totalTrials,
      trailing: Text(
        l10n.gameProgressFraction(_trial + 1, _totalTrials),
        style: TextStyle(
          color: MindCheckColors.textPrimary.withValues(alpha: 0.7),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: MindCheckCard(
              child: Text(l10n.goNoGoHint),
            ),
          ),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _stimulus == null
                    ? const SizedBox(key: ValueKey('empty'), width: 160, height: 160)
                    : GestureDetector(
                        key: ValueKey(_trial),
                        onTap: _tap,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            color: _stimulus == _StimulusType.go
                                ? MindCheckColors.goStimulus
                                : MindCheckColors.noGoStimulus,
                            shape: _stimulus == _StimulusType.go
                                ? BoxShape.circle
                                : BoxShape.rectangle,
                            borderRadius: _stimulus == _StimulusType.go
                                ? null
                                : BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                blurRadius: 24,
                                offset: Offset(0, 8),
                                color: Colors.black26,
                              ),
                            ],
                          ),
                          child: _feedback != null
                              ? Icon(
                                  _feedback == 'correct'
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: Colors.white,
                                  size: 64,
                                )
                              : null,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _demoShape({required bool circle, required String label}) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: circle
                ? MindCheckColors.goStimulus
                : MindCheckColors.noGoStimulus,
            shape: circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: circle ? null : BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: MindCheckColors.accent,
          ),
        ),
      ],
    );
  }
}
