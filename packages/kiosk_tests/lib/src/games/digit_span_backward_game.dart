import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import '../widgets/test_exit.dart';
import '../widgets/test_shell.dart';

const _initialDigits = 2;
const _digitDisplayMs = 1000;
const _digitGapMs = 300;

/// Digit span backward — enter digits in reverse order after presentation.
class DigitSpanBackwardGame extends StatefulWidget {
  const DigitSpanBackwardGame({super.key});

  @override
  State<DigitSpanBackwardGame> createState() => _DigitSpanBackwardGameState();
}

class _DigitSpanBackwardGameState extends State<DigitSpanBackwardGame> {
  final _rng = Random();
  var _started = false;
  var _trial = 0;
  var _digitCount = _initialDigits;
  var _correctTrials = 0;
  var _longestSpan = 0;
  final _reactionTimes = <int>[];
  var _trialInLength = 1;

  List<int> _sequence = [];
  List<int> _userInput = [];
  _MemPhase _phase = _MemPhase.showing;
  var _digitIndex = -1;
  String? _feedback;
  DateTime? _recallStart;

  List<int> get _expected => _sequence.reversed.toList();

  @override
  Widget build(BuildContext context) {
    final l10n = KioskLocalizations.of(context)!;

    if (!_started) {
      return GameInstructionScreen(
        badgeLabel: l10n.digitSpanBackBadge,
        badgeIcon: Icons.swap_horiz,
        title: l10n.digitSpanBackTitle,
        instructions: l10n.digitSpanBackInstructions,
        subtitle: l10n.digitSpanBackSubtitle,
        startButtonLabel: l10n.gameStartChallenge,
        demo: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [5, 8, 2]
                  .map(
                    (d) => Container(
                      width: 56,
                      height: 56,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: MindCheckColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '$d',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            Icon(
              Icons.arrow_downward,
              color: MindCheckColors.textPrimary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.digitSpanBackDemoAnswer,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: MindCheckColors.accent,
              ),
            ),
          ],
        ),
        onStart: () {
          setState(() => _started = true);
          _startTrial();
        },
        exitTestLabel: l10n.exitTest,
        onExitTest: () => requestTestExit(context),
      );
    }

    return TestShell(
      title: l10n.digitSpanBackGameTitle,
      trailing: Text(l10n.gameTrial(_trial + 1)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _statusBar(l10n),
            const SizedBox(height: 24),
            Expanded(child: _displayArea()),
            if (_phase == _MemPhase.input) _numberPad(l10n),
          ],
        ),
      ),
    );
  }

  Widget _statusBar(KioskLocalizations l10n) {
    return MindCheckCard(
      child: Text(
        switch (_phase) {
          _MemPhase.showing =>
            l10n.digitSpanBackWatchDigits(_sequence.length),
          _MemPhase.input => l10n.digitSpanBackEnterNumbers(
              _userInput.length,
              _sequence.length,
            ),
          _MemPhase.feedback => _feedback == 'correct'
              ? l10n.digitSpanBackPerfectRecall
              : l10n.digitSpanBackNotQuiteRight,
        },
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _displayArea() {
    if (_phase == _MemPhase.showing &&
        _digitIndex >= 0 &&
        _digitIndex < _sequence.length) {
      return Center(
        child: Container(
          width: 128,
          height: 128,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: MindCheckColors.accent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            '${_sequence[_digitIndex]}',
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
    if (_phase == _MemPhase.input) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          ..._userInput.map(
            (d) => Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MindCheckColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('$d', style: const TextStyle(fontSize: 22)),
            ),
          ),
          if (_userInput.length < _sequence.length)
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                border: Border.all(
                  color: MindCheckColors.textPrimary.withValues(alpha: 0.2),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
        ],
      );
    }
    if (_phase == _MemPhase.feedback) {
      return Center(
        child: Icon(
          _feedback == 'correct' ? Icons.check_circle : Icons.cancel,
          size: 96,
          color: _feedback == 'correct'
              ? MindCheckColors.success
              : MindCheckColors.error,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _numberPad(KioskLocalizations l10n) {
    final isFull = _userInput.length == _sequence.length;
    final hasInput = _userInput.isNotEmpty;
    final muted = MindCheckColors.textPrimary.withValues(alpha: 0.35);

    return Column(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: List.generate(10, (d) {
            return SizedBox(
              width: 64,
              height: 52,
              child: Material(
                color: MindCheckColors.surface,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: !isFull
                      ? () => setState(() => _userInput = [..._userInput, d])
                      : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Center(
                    child: Text('$d', style: const TextStyle(fontSize: 22)),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: hasInput
                    ? () => setState(() => _userInput = [])
                    : null,
                style: TextButton.styleFrom(
                  foregroundColor: hasInput ? null : muted,
                ),
                child: Text(l10n.gameClear),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextButton.icon(
                onPressed: hasInput
                    ? () => setState(
                          () => _userInput =
                              _userInput.sublist(0, _userInput.length - 1),
                        )
                    : null,
                style: TextButton.styleFrom(
                  foregroundColor: hasInput ? null : muted,
                ),
                icon: Icon(
                  Icons.backspace_outlined,
                  size: 18,
                  color: hasInput ? null : muted,
                ),
                label: Text(isFull ? l10n.gameEdit : l10n.gameDeleteLast),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Opacity(
          opacity: isFull ? 1 : 0.45,
          child: MindCheckPrimaryButton(
            label: l10n.gameSubmitAnswer,
            icon: Icons.check,
            onPressed: isFull ? _submit : null,
          ),
        ),
      ],
    );
  }

  List<int> _generateSequence(int length) {
    bool hasRun(List<int> seq) {
      for (var i = 0; i < seq.length - 2; i++) {
        final d1 = seq[i + 1] - seq[i];
        final d2 = seq[i + 2] - seq[i + 1];
        if ((d1 == 1 && d2 == 1) || (d1 == -1 && d2 == -1)) return true;
      }
      return false;
    }

    final pool = List.generate(9, (i) => i + 1);
    for (var attempt = 0; attempt < 100; attempt++) {
      pool.shuffle(_rng);
      final candidate = pool.take(length).toList();
      if (!hasRun(candidate)) return candidate;
    }
    pool.shuffle(_rng);
    return pool.take(length).toList();
  }

  void _startTrial() {
    setState(() {
      _sequence = _generateSequence(_digitCount);
      _userInput = [];
      _digitIndex = -1;
      _phase = _MemPhase.showing;
      _feedback = null;
    });
    Future.delayed(
      const Duration(milliseconds: 500),
      () => _showDigitAt(0),
    );
  }

  void _showDigitAt(int index) {
    if (!mounted || _phase != _MemPhase.showing) return;

    setState(() => _digitIndex = index);

    Future.delayed(
      Duration(milliseconds: _digitDisplayMs + _digitGapMs),
      () {
        if (!mounted || _phase != _MemPhase.showing) return;

        if (index + 1 >= _sequence.length) {
          Future.delayed(const Duration(milliseconds: 1000), () {
            if (!mounted) return;
            setState(() {
              _phase = _MemPhase.input;
              _recallStart = DateTime.now();
            });
          });
        } else {
          _showDigitAt(index + 1);
        }
      },
    );
  }

  void _submit() {
    final rt = DateTime.now().difference(_recallStart!).inMilliseconds;
    _reactionTimes.add(rt);
    final expected = _expected;
    final correct = List.generate(
      expected.length,
      (i) => _userInput[i] == expected[i],
    ).every((x) => x);

    setState(() {
      _phase = _MemPhase.feedback;
      _feedback = correct ? 'correct' : 'incorrect';
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      _trial++;
      if (correct) {
        _correctTrials++;
        if (_digitCount > _longestSpan) _longestSpan = _digitCount;
        if (_digitCount >= 9) {
          _finish();
        } else {
          setState(() {
            _digitCount++;
            _trialInLength = 1;
          });
          _startTrial();
        }
      } else {
        if (_trialInLength == 1) {
          setState(() => _trialInLength = 2);
          _startTrial();
        } else {
          _finish();
        }
      }
    });
  }

  void _finish() {
    final total = _trial;
    final accuracy =
        total == 0 ? 0 : ((_correctTrials / total) * 100).round();
    final avgRt = _reactionTimes.isEmpty
        ? 0
        : (_reactionTimes.reduce((a, b) => a + b) / _reactionTimes.length)
            .round();
    Navigator.of(context).pop({
      'totalTrials': total,
      'correctRecalls': _correctTrials,
      'averageDigitSpan': _longestSpan,
      'longestSpan': _longestSpan,
      'averageReactionTime': avgRt,
      'accuracy': accuracy,
    });
  }
}

enum _MemPhase { showing, input, feedback }
