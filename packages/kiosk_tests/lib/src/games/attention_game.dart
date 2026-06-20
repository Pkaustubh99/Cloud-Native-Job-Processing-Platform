import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import '../widgets/test_exit.dart';
import '../widgets/test_shell.dart';

const _gridSize = 4;
const _gridSpacing = 10.0;
const _startingLength = 2;
const _maxLength = 9;
const _flashDuration = Duration(milliseconds: 500);
const _flashInterval = Duration(milliseconds: 250);

/// MindCheck spatial span (Corsi-style) game.
class AttentionGame extends StatefulWidget {
  const AttentionGame({super.key});

  @override
  State<AttentionGame> createState() => _AttentionGameState();
}

class _AttentionGameState extends State<AttentionGame> {
  final _rng = Random();
  var _started = false;
  var _trial = 0;
  var _seqLength = _startingLength;
  var _correctSequences = 0;
  var _longest = 0;
  final _reactionTimes = <int>[];
  var _trialsAtLength = 0;
  var _correctAtLength = 0;

  List<int> _sequence = [];
  List<int> _userSequence = [];
  int? _flashingIndex;
  _Phase _phase = _Phase.showing;
  String? _feedback;
  DateTime? _inputStart;

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;

    if (!_started) {
      return GameInstructionScreen(
        badgeLabel: l10n.attentionBadge,
        badgeIcon: Icons.grid_on,
        title: l10n.attentionTitle,
        instructions: l10n.attentionInstructions,
        subtitle: l10n.attentionSubtitle,
        startButtonLabel: l10n.gameStartChallenge,
        demo: _demoGrid(),
        onStart: () {
          setState(() => _started = true);
          _startTrial();
        },
        exitTestLabel: l10n.exitTest,
        onExitTest: () => requestTestExit(context),
      );
    }

    return TestShell(
      title: l10n.attentionGameTitle,
      progress: min((_trial + 1) * 0.08, 0.95),
      trailing: Text(l10n.gameTrial(_trial + 1)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _statusCard(l10n),
            const SizedBox(height: 16),
            Expanded(child: _grid()),
            _progressDots(),
          ],
        ),
      ),
    );
  }

  Widget _progressDots() {
    return SizedBox(
      height: 20,
      child: _sequence.isEmpty
          ? const SizedBox.shrink()
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _sequence.length,
                (i) => Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _phase == _Phase.input && i < _userSequence.length
                        ? MindCheckColors.accent
                        : Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _statusCard(KioskLocalizations l10n) {
    final isFeedback = _phase == _Phase.feedback;
    Color bg = MindCheckColors.surface;
    if (isFeedback) {
      bg = _feedback == 'correct'
          ? const Color(0xFFDCFCE7)
          : const Color(0xFFFEE2E2);
    }
    return Container(
      width: double.infinity,
      height: 88,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          switch (_phase) {
            _Phase.showing => l10n.attentionWatchSequence,
            _Phase.input => l10n.attentionYourTurn(
                _userSequence.length,
                _sequence.length,
              ),
            _Phase.feedback => _feedback == 'correct'
                ? l10n.attentionPerfect(_sequence.length)
                : l10n.attentionNotQuite,
          },
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _grid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gaps = _gridSpacing * (_gridSize - 1);
        final maxCellFromWidth = (constraints.maxWidth - gaps) / _gridSize;
        final maxCellFromHeight = (constraints.maxHeight - gaps) / _gridSize;
        final cellSize = min(maxCellFromWidth, maxCellFromHeight);
        final gridSide = cellSize * _gridSize + gaps;

        return Center(
          child: SizedBox(
            width: gridSide,
            height: gridSide,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _gridSize,
                crossAxisSpacing: _gridSpacing,
                mainAxisSpacing: _gridSpacing,
                childAspectRatio: 1,
              ),
              itemCount: _gridSize * _gridSize,
              itemBuilder: (context, index) => _cell(index),
            ),
          ),
        );
      },
    );
  }

  Widget _cell(int index) {
    final flashing = _flashingIndex == index;
    final selected = _phase == _Phase.input && _userSequence.contains(index);
    return Material(
      color: flashing || selected
          ? MindCheckColors.accent
          : MindCheckColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: _phase == _Phase.input ? () => _onCell(index) : null,
        borderRadius: BorderRadius.circular(12),
        child: selected
            ? Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: MindCheckColors.textPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _demoGrid() {
    return SizedBox(
      width: 200,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemCount: 16,
        itemBuilder: (_, i) => Container(
          decoration: BoxDecoration(
            color: [1, 6, 11].contains(i)
                ? MindCheckColors.accent
                : MindCheckColors.surface,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  List<int> _generateSequence(int length) {
    bool isAdjacent(int a, int b) {
      final diff = (a - b).abs();
      if (diff == 1) return a ~/ _gridSize == b ~/ _gridSize;
      return diff == _gridSize;
    }

    final seq = <int>[];
    var attempts = 0;
    while (seq.length < length && attempts < 1000) {
      attempts++;
      final idx = _rng.nextInt(_gridSize * _gridSize);
      if (seq.contains(idx)) continue;
      if (seq.isNotEmpty && isAdjacent(seq.last, idx)) continue;
      seq.add(idx);
    }
    return seq;
  }

  void _startTrial() {
    _sequence = _generateSequence(_seqLength);
    _userSequence = [];
    _flashingIndex = null;
    _phase = _Phase.showing;
    _feedback = null;
    Future.delayed(const Duration(milliseconds: 800), _showSequenceStep);
  }

  void _showSequenceStep([int step = 0]) {
    if (!mounted) return;
    if (step >= _sequence.length) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          _phase = _Phase.input;
          _inputStart = DateTime.now();
        });
      });
      return;
    }
    setState(() => _flashingIndex = _sequence[step]);
    Future.delayed(_flashDuration, () {
      if (!mounted) return;
      setState(() => _flashingIndex = null);
      Future.delayed(_flashInterval, () => _showSequenceStep(step + 1));
    });
  }

  void _onCell(int index) {
    final next = [..._userSequence, index];
    setState(() => _userSequence = next);
    if (next.length < _sequence.length) return;

    final correct = List.generate(
      _sequence.length,
      (i) => next[i] == _sequence[i],
    ).every((x) => x);

    final rt = DateTime.now().difference(_inputStart!).inMilliseconds;
    _reactionTimes.add(rt);
    _trial++;
    _trialsAtLength++;
    if (correct) {
      _correctSequences++;
      _correctAtLength++;
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.feedback;
        _feedback = correct ? 'correct' : 'incorrect';
      });
      Future.delayed(const Duration(milliseconds: 1500), _afterTrial);
    });
  }

  void _afterTrial() {
    if (!mounted) return;
    if (_trialsAtLength < 3) {
      _startTrial();
      return;
    }

    if (_correctAtLength >= 2) {
      if (_seqLength > _longest) _longest = _seqLength;
      if (_seqLength < _maxLength) {
        _seqLength++;
        _trialsAtLength = 0;
        _correctAtLength = 0;
        _startTrial();
      } else {
        _finish();
      }
    } else {
      _finish();
    }
  }

  void _finish() {
    final total = _trial;
    final accuracy =
        total == 0 ? 0 : ((_correctSequences / total) * 100).round();
    final avgRt = _reactionTimes.isEmpty
        ? 0
        : (_reactionTimes.reduce((a, b) => a + b) / _reactionTimes.length)
            .round();
    Navigator.of(context).pop({
      'totalTrials': total,
      'correctSequences': _correctSequences,
      'longestSequence': _longest,
      'averageSpan': _longest,
      'accuracy': accuracy,
      'averageReactionTime': avgRt,
    });
  }
}

enum _Phase { showing, input, feedback }
