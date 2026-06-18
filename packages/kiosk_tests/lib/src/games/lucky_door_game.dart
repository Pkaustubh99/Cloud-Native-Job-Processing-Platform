import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import 'game_instruction_demos.dart';
import 'game_widgets.dart';
import 'lucky_door_reward_sets.dart';
import '../widgets/test_exit.dart';
import '../widgets/test_shell.dart';

const _practiceTrials = 2;

enum _DoorKind { rareLoss, rareGain }

enum _LuckyPhase {
  intro,
  practice,
  task,
  practiceDone,
  blockTransition,
  complete,
}

enum _TrialStep {
  fixation,
  choice,
  postFixation,
  reveal,
  outcome,
  tally,
}

class _LuckyTrial {
  const _LuckyTrial({
    required this.setPosition,
    required this.rareLossOutcome,
    required this.rareGainOutcome,
    required this.leftKind,
    required this.rightKind,
  });

  final int setPosition;
  final int rareLossOutcome;
  final int rareGainOutcome;
  final _DoorKind leftKind;
  final _DoorKind rightKind;
}

/// Risky decision-making — choose between two doors (Module 8 Lucky Door).
class LuckyDoorGame extends StatefulWidget {
  const LuckyDoorGame({super.key});

  @override
  State<LuckyDoorGame> createState() => _LuckyDoorGameState();
}

class _LuckyDoorGameState extends State<LuckyDoorGame> {
  final _rng = Random();
  _LuckyPhase _phase = _LuckyPhase.intro;
  _TrialStep _step = _TrialStep.fixation;
  late List<_LuckyTrial> _trials;
  var _trialIndex = 0;
  var _totalCoins = 0;
  _LuckyTrial? _current;
  _DoorKind? _chosen;
  int? _lastOutcome;
  Timer? _timer;
  var _rareLossChoices = 0;
  var _rareGainChoices = 0;
  int? _block1RewardSetIndex;
  int? _block2RewardSetIndex;
  var _blockIndex = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<_LuckyTrial> _buildBlockTrials(
    LuckyDoorRewardSet set, {
    required bool leftRareLoss,
    int count = luckyDoorTrialsPerBlock,
  }) {
    final leftKind = leftRareLoss ? _DoorKind.rareLoss : _DoorKind.rareGain;
    final rightKind = leftRareLoss ? _DoorKind.rareGain : _DoorKind.rareLoss;
    final trials = <_LuckyTrial>[];
    for (var i = 0; i < count; i++) {
      trials.add(_LuckyTrial(
        setPosition: i,
        rareLossOutcome: set.rareLossOutcomes[i],
        rareGainOutcome: set.rareGainOutcomes[i],
        leftKind: leftKind,
        rightKind: rightKind,
      ));
    }
    return trials;
  }

  LuckyDoorRewardSet _rewardSetForBlock(int blockIndex) {
    if (blockIndex == 0) {
      return luckyDoorRewardSets[_block1RewardSetIndex!];
    }
    return luckyDoorBlock2RewardSets[_block2RewardSetIndex!];
  }

  List<_LuckyTrial> _buildTrials({
    required int count,
    required LuckyDoorRewardSet set,
    required bool leftRareLoss,
    bool shuffle = true,
  }) {
    final trials = _buildBlockTrials(
      set,
      leftRareLoss: leftRareLoss,
      count: count,
    );
    if (shuffle) {
      trials.shuffle(_rng);
    }
    return trials;
  }

  void _pickBlock1RewardSet() {
    _block1RewardSetIndex = _rng.nextInt(luckyDoorRewardSets.length);
  }

  void _pickBlock2RewardSet() {
    _block2RewardSetIndex = _rng.nextInt(luckyDoorBlock2RewardSets.length);
  }

  void _startBlock(int blockIndex) {
    final set = _rewardSetForBlock(blockIndex);
    final leftRareLoss = _rng.nextBool();
    setState(() {
      _phase = _LuckyPhase.task;
      _blockIndex = blockIndex;
      _trials = _buildBlockTrials(set, leftRareLoss: leftRareLoss)..shuffle(_rng);
      _trialIndex = 0;
      _current = null;
      _chosen = null;
      _lastOutcome = null;
    });
    _runStep(_TrialStep.fixation);
  }

  void _startPractice() {
    _pickBlock1RewardSet();
    final leftRareLoss = _rng.nextBool();
    setState(() {
      _phase = _LuckyPhase.practice;
      _trials = _buildTrials(
        count: _practiceTrials,
        set: luckyDoorRewardSets[_block1RewardSetIndex!],
        leftRareLoss: leftRareLoss,
      );
      _trialIndex = 0;
      _totalCoins = 0;
      _rareLossChoices = 0;
      _rareGainChoices = 0;
      _current = null;
    });
    _runStep(_TrialStep.fixation);
  }

  void _startTask() {
    setState(() {
      _totalCoins = 0;
      _rareLossChoices = 0;
      _rareGainChoices = 0;
    });
    _startBlock(0);
  }

  void _continueAfterBlockTransition() {
    _pickBlock2RewardSet();
    _startBlock(1);
  }

  void _runStep(_TrialStep step) {
    _step = step;
    setState(() {});
    _timer?.cancel();

    switch (step) {
      case _TrialStep.fixation:
      case _TrialStep.postFixation:
      case _TrialStep.reveal:
      case _TrialStep.outcome:
      case _TrialStep.tally:
        _timer = Timer(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          switch (step) {
            case _TrialStep.fixation:
              _runStep(_TrialStep.choice);
            case _TrialStep.postFixation:
              _runStep(_TrialStep.reveal);
            case _TrialStep.reveal:
              _runStep(_TrialStep.outcome);
            case _TrialStep.outcome:
              _runStep(_TrialStep.tally);
            case _TrialStep.tally:
              _advanceTrial();
            case _TrialStep.choice:
              break;
          }
        });
      case _TrialStep.choice:
        break;
    }
  }

  void _advanceTrial() {
    _trialIndex++;
    _chosen = null;
    _lastOutcome = null;
    if (_trialIndex >= _trials.length) {
      if (_phase == _LuckyPhase.practice) {
        setState(() => _phase = _LuckyPhase.practiceDone);
      } else if (_blockIndex < luckyDoorBlockCount - 1) {
        setState(() => _phase = _LuckyPhase.blockTransition);
      } else {
        setState(() => _phase = _LuckyPhase.complete);
      }
      return;
    }
    _current = _trials[_trialIndex];
    _runStep(_TrialStep.fixation);
  }

  void _choose(bool right) {
    if (_step != _TrialStep.choice) return;
    _timer?.cancel();
    final trial = _trials[_trialIndex];
    _current = trial;
    final kind = right ? trial.rightKind : trial.leftKind;
    _chosen = kind;
    if (kind == _DoorKind.rareLoss) {
      _rareLossChoices++;
    } else {
      _rareGainChoices++;
    }
    final amount = kind == _DoorKind.rareLoss
        ? trial.rareLossOutcome
        : trial.rareGainOutcome;
    _lastOutcome = amount;
    _totalCoins += amount;
    _runStep(_TrialStep.postFixation);
  }

  int _rewardUnits(int amount) => max(1, amount.abs() ~/ 10);

  Map<String, dynamic> _metrics() => {
        'totalTrials': luckyDoorTrialsPerBlock * luckyDoorBlockCount,
        'totalCoins': _totalCoins,
        'rareLossChoices': _rareLossChoices,
        'rareGainChoices': _rareGainChoices,
        'rewardSetId': luckyDoorRewardSets[_block1RewardSetIndex!].id,
        'block2RewardSetId':
            luckyDoorBlock2RewardSets[_block2RewardSetIndex!].id,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;

    if (_phase == _LuckyPhase.intro) {
      return GameStepInstructionScreen(
        badgeLabel: l10n.luckyDoorBadge,
        badgeIcon: Icons.door_front_door,
        title: l10n.luckyDoorTitle,
        steps: [
          GameInstructionStep(
            title: l10n.luckyDoorStep1Title,
            description: l10n.luckyDoorStep1Desc,
            demo: const LuckyDoorAnimatedDemo(),
          ),
          GameInstructionStep(
            title: l10n.luckyDoorStep2Title,
            description: l10n.luckyDoorStep2Desc,
            demo: const LuckyDoorAnimatedDemo(),
          ),
          GameInstructionStep(
            title: l10n.luckyDoorStep3Title,
            description: l10n.luckyDoorStep3Desc,
            demo: MindCheckCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.monetization_on,
                      color: MindCheckColors.accent, size: 40),
                  const SizedBox(width: 8),
                  Text(
                    l10n.luckyDoorMyCoins,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
        startButtonLabel: l10n.gameStartChallenge,
        onStart: _startPractice,
        exitTestLabel: l10n.exitTest,
        onExitTest: () => requestTestExit(context),
      );
    }

    if (_phase == _LuckyPhase.practiceDone) {
      return TestShell(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.luckyDoorPracticeDone,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                MindCheckPrimaryButton(
                  label: l10n.continueLabel,
                  icon: Icons.arrow_forward,
                  onPressed: _startTask,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_phase == _LuckyPhase.blockTransition) {
      return TestShell(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.luckyDoorBlockStartTitle(2, luckyDoorBlockCount),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.luckyDoorBlock2Message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                MindCheckPrimaryButton(
                  label: l10n.continueLabel,
                  icon: Icons.arrow_forward,
                  onPressed: _continueAfterBlockTransition,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_phase == _LuckyPhase.complete) {
      return TestShell(
        showExitTest: false,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                Text(
                  l10n.luckyDoorTotalCoins(_totalCoins),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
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

    if (_trialIndex < _trials.length) {
      _current ??= _trials[_trialIndex];
    }

    final total = _trials.length;
    return TestShell(
      title: l10n.luckyDoorGameTitle,
      progress: total == 0 ? 0 : (_trialIndex + 1) / total,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on, color: MindCheckColors.accent, size: 20),
          const SizedBox(width: 4),
          Text('$_totalCoins'),
        ],
      ),
      body: Center(
        child: switch (_step) {
          _TrialStep.fixation || _TrialStep.postFixation => const GameFixationCross(
              size: 56,
            ),
          _TrialStep.choice => _DoorChoice(
              onLeft: () => _choose(false),
              onRight: () => _choose(true),
            ),
          _TrialStep.reveal => _DoorReveal(chosenRight: _chosen == _current?.rightKind),
          _TrialStep.outcome => _OutcomeVisual(
              amount: _lastOutcome ?? 0,
              unitCount: _rewardUnits(_lastOutcome ?? 0),
            ),
          _TrialStep.tally => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.savings, size: 48, color: MindCheckColors.accent),
                const SizedBox(height: 8),
                Text(
                  l10n.luckyDoorMyCoins,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '$_totalCoins',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
        },
      ),
    );
  }
}

class _DoorChoice extends StatelessWidget {
  const _DoorChoice({required this.onLeft, required this.onRight});

  final VoidCallback onLeft;
  final VoidCallback onRight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _DoorButton(label: '1', onTap: onLeft),
        const SizedBox(width: 48),
        _DoorButton(label: '2', onTap: onRight),
      ],
    );
  }
}

class _DoorReveal extends StatelessWidget {
  const _DoorReveal({required this.chosenRight});

  final bool chosenRight;

  @override
  Widget build(BuildContext context) {
    return _DoorButton(
      label: chosenRight ? '2' : '1',
      onTap: () {},
      highlighted: true,
    );
  }
}

class _DoorButton extends StatelessWidget {
  const _DoorButton({
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted
          ? MindCheckColors.accent
          : MindCheckColors.textPrimary.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 100,
          height: 140,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2, color: Colors.white, size: 48),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutcomeVisual extends StatelessWidget {
  const _OutcomeVisual({
    required this.amount,
    required this.unitCount,
  });

  final int amount;
  final int unitCount;

  @override
  Widget build(BuildContext context) {
    final positive = amount >= 0;
    final icon = positive ? Icons.shopping_bag : Icons.science;
    final iconColor = positive ? const Color(0xFFF59E0B) : MindCheckColors.error;
    final label = '${positive ? '+' : ''}$amount';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1.0),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: positive ? MindCheckColors.success : MindCheckColors.error,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < unitCount; i++)
                Icon(
                  icon,
                  size: 28,
                  color: iconColor,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
