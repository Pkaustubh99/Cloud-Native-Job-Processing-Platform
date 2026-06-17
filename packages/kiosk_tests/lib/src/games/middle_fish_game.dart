import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import 'game_instruction_demos.dart';
import 'game_widgets.dart';

const _practiceTrials = 4;
const _taskTrials = 20;
const _practicePassAccuracy = 50;

enum _FishDir { left, right }

enum _Phase { intro, practice, task, interimFeedback }

enum _TrialStep { cue, target, response, feedback, idle }

class _FishTrial {
  const _FishTrial({required this.middle, required this.congruent});

  final _FishDir middle;
  final bool congruent;

  bool get correctResponseRight => middle == _FishDir.right;

  List<_FishDir> get orientations {
    if (congruent) return List<_FishDir>.filled(5, middle);
    final flank =
        middle == _FishDir.left ? _FishDir.right : _FishDir.left;
    return [flank, flank, middle, flank, flank];
  }
}

class _TrialResult {
  const _TrialResult({
    required this.correct,
    required this.reactionTimeMs,
    required this.congruent,
  });

  final bool correct;
  final int reactionTimeMs;
  final bool congruent;
}

List<_FishTrial> _buildTrialList(int count) {
  const types = <_FishTrial>[
    _FishTrial(middle: _FishDir.left, congruent: true),
    _FishTrial(middle: _FishDir.right, congruent: true),
    _FishTrial(middle: _FishDir.left, congruent: false),
    _FishTrial(middle: _FishDir.right, congruent: false),
  ];
  final perType = max(1, count ~/ types.length);
  final trials = <_FishTrial>[];
  for (final t in types) {
    trials.addAll(List<_FishTrial>.filled(perType, t));
  }
  while (trials.length < count) {
    trials.add(types[trials.length % types.length]);
  }
  trials.shuffle(Random());
  return trials;
}

/// Eriksen flanker task — identify middle fish direction (Module 2 Middle Fish).
class MiddleFishGame extends StatefulWidget {
  const MiddleFishGame({super.key});

  @override
  State<MiddleFishGame> createState() => _MiddleFishGameState();
}

class _MiddleFishGameState extends State<MiddleFishGame> {
  _Phase _phase = _Phase.intro;
  _TrialStep _step = _TrialStep.idle;
  late List<_FishTrial> _trials;
  var _trialIndex = 0;
  final _results = <_TrialResult>[];
  _FishTrial? _current;
  bool? _lastCorrect;
  DateTime? _targetShownAt;
  bool? _respondedRight;
  Timer? _timer;
  var _practiceAttempts = 1;
  String? _interimMessage;
  int? _interimAccuracy;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startPractice() {
    setState(() {
      _phase = _Phase.practice;
      _trials = _buildTrialList(_practiceTrials);
      _trialIndex = 0;
      _results.clear();
    });
    _runTrial();
  }

  void _startTask() {
    setState(() {
      _phase = _Phase.task;
      _trials = _buildTrialList(_taskTrials);
      _trialIndex = 0;
      _results.clear();
    });
    _runTrial();
  }

  void _runTrial() {
    if (_trialIndex >= _trials.length) {
      _onBlockComplete();
      return;
    }
    _current = _trials[_trialIndex];
    _step = _TrialStep.cue;
    _lastCorrect = null;
    _respondedRight = null;
    setState(() {});
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() => _step = _TrialStep.target);
      _targetShownAt = DateTime.now();
      _timer = Timer(const Duration(milliseconds: 100), () {
        if (!mounted) return;
        setState(() => _step = _TrialStep.response);
        _timer = Timer(const Duration(seconds: 1), () {
          if (!mounted || _respondedRight != null) return;
          _finishTrial(correct: false, reactionTimeMs: 1000);
        });
      });
    });
  }

  void _respond(bool right) {
    if (_step != _TrialStep.response || _respondedRight != null) return;
    _respondedRight = right;
    _timer?.cancel();
    final rt = DateTime.now().difference(_targetShownAt!).inMilliseconds;
    final correct = right == _current!.correctResponseRight;
    _finishTrial(correct: correct, reactionTimeMs: rt);
  }

  void _finishTrial({required bool correct, required int reactionTimeMs}) {
    _results.add(_TrialResult(
      correct: correct,
      reactionTimeMs: reactionTimeMs,
      congruent: _current!.congruent,
    ));
    setState(() {
      _step = _TrialStep.feedback;
      _lastCorrect = correct;
    });
    _timer = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      setState(() => _step = _TrialStep.idle);
      _timer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        _trialIndex++;
        _runTrial();
      });
    });
  }

  int _accuracyPercent(List<_TrialResult> results) {
    if (results.isEmpty) return 0;
    final correct = results.where((r) => r.correct).length;
    return ((correct / results.length) * 100).round();
  }

  void _onBlockComplete() {
    final accuracy = _accuracyPercent(_results);
    if (_phase == _Phase.practice) {
      if (accuracy >= _practicePassAccuracy) {
        setState(() {
          _phase = _Phase.interimFeedback;
          _interimAccuracy = accuracy;
          _interimMessage = 'practice_pass';
        });
      } else {
        _practiceAttempts++;
        setState(() {
          _phase = _Phase.interimFeedback;
          _interimAccuracy = accuracy;
          _interimMessage = 'practice_fail';
        });
      }
      return;
    }
    Navigator.of(context).pop(_metrics(accuracy));
  }

  Map<String, dynamic> _metrics(int accuracy) {
    final rts = _results.map((r) => r.reactionTimeMs).toList();
    final congruent = _results.where((r) => r.congruent).toList();
    final incongruent = _results.where((r) => !r.congruent).toList();
    return {
      'totalTrials': _results.length,
      'correctTrials': _results.where((r) => r.correct).length,
      'accuracy': accuracy,
      'averageReactionTime': rts.isEmpty
          ? 0
          : (rts.reduce((a, b) => a + b) / rts.length).round(),
      'congruentAccuracy': _accuracyPercent(congruent),
      'incongruentAccuracy': _accuracyPercent(incongruent),
      'practiceAttempts': _practiceAttempts,
    };
  }

  List<GameInstructionStep> _instructionSteps(KioskLocalizations l10n) {
    return [
      GameInstructionStep(
        title: l10n.middleFishStep1Title,
        description: l10n.middleFishStep1Desc,
        demo: const PulsingFixationDemo(),
      ),
      GameInstructionStep(
        title: l10n.middleFishStep2Title,
        description: l10n.middleFishStep2Desc,
        demo: const MiddleFishAnimatedDemo(incongruent: true),
      ),
      GameInstructionStep(
        title: l10n.middleFishStep3Title,
        description: l10n.middleFishStep3Desc,
        demo: const MiddleFishDemoPanel(
          congruent: false,
          middleFacesRight: true,
          showTapHints: true,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;

    if (_phase == _Phase.intro) {
      return GameStepInstructionScreen(
        badgeLabel: l10n.middleFishBadge,
        badgeIcon: Icons.set_meal,
        title: l10n.middleFishTitle,
        steps: _instructionSteps(l10n),
        startButtonLabel: l10n.gameStartChallenge,
        onStart: _startPractice,
      );
    }

    if (_phase == _Phase.interimFeedback) {
      final accuracy = _interimAccuracy ?? 0;
      final isPass = _interimMessage == 'practice_pass';
      return MindCheckScaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.gameAccuracyPercent(accuracy),
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GameAccuracyBar(accuracyPercent: accuracy),
                const SizedBox(height: 24),
                Text(
                  isPass
                      ? l10n.middleFishPracticePass
                      : l10n.middleFishPracticeRetry,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                MindCheckPrimaryButton(
                  label: isPass ? l10n.continueLabel : l10n.middleFishTryAgain,
                  icon: Icons.arrow_forward,
                  onPressed: isPass ? _startTask : _startPractice,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final total = _trials.length;
    final showFish = _step == _TrialStep.target;
    final showFeedback = _step == _TrialStep.feedback;

    return MindCheckScaffold(
      title: l10n.middleFishGameTitle,
      progress: (_trialIndex + 1) / total,
      trailing: Text(
        l10n.gameProgressFraction(_trialIndex + 1, total),
        style: TextStyle(
          color: MindCheckColors.textPrimary.withValues(alpha: 0.7),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: Center(
              child: Text(
                l10n.middleFishHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTapUp: (d) {
                    _respond(d.localPosition.dx > constraints.maxWidth / 2);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  const GameFixationCross(size: 56),
                  if (showFish && _current != null)
                    Positioned.fill(
                      child: _FishCluster(orientations: _current!.orientations),
                    ),
                  if (showFeedback)
                    Positioned(
                      top: 24,
                      child: GameFaceFeedback(correct: _lastCorrect ?? false),
                    ),
                ],
              ),
                );
              },
            ),
          ),
          SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '← ${l10n.middleFishTapLeft}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: MindCheckColors.textPrimary.withValues(
                        alpha: _step == _TrialStep.response ? 1 : 0.4,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${l10n.middleFishTapRight} →',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: MindCheckColors.textPrimary.withValues(
                        alpha: _step == _TrialStep.response ? 1 : 0.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FishCluster extends StatelessWidget {
  const _FishCluster({required this.orientations});

  final List<_FishDir> orientations;

  static const _slots = <Alignment>[
    Alignment(-0.82, -0.55),
    Alignment(-0.38, -0.78),
    Alignment(0.0, -0.62),
    Alignment(0.38, -0.78),
    Alignment(0.82, -0.55),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        for (var i = 0; i < orientations.length; i++)
          Align(
            alignment: _slots[i],
            child: _FishIcon(
              facesRight: orientations[i] == _FishDir.right,
              highlight: i == 2,
            ),
          ),
      ],
    );
  }
}

class _FishIcon extends StatelessWidget {
  const _FishIcon({required this.facesRight, required this.highlight});

  final bool facesRight;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: highlight
          ? BoxDecoration(
              color: MindCheckColors.accent.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      child: Transform.rotate(
        angle: facesRight ? 0 : pi,
        child: Icon(
          Icons.arrow_forward,
          size: highlight ? 40 : 32,
          color: const Color(0xFF3B82F6),
        ),
      ),
    );
  }
}
