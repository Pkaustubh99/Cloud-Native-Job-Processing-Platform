import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

const _totalSteps = 5;
const _subtract = 7;

/// MindCheck serial-7s counting game.
class CountingGame extends StatefulWidget {
  const CountingGame({super.key});

  @override
  State<CountingGame> createState() => _CountingGameState();
}

class _CountingGameState extends State<CountingGame> {
  final _rng = Random();
  late final int _startingNumber;
  var _started = false;
  var _step = 0;
  var _input = '';
  var _correct = 0;
  var _incorrect = 0;
  final _reactionTimes = <int>[];
  DateTime? _stepStart;
  DateTime? _sessionStart;
  var _showingFeedback = false;

  @override
  void initState() {
    super.initState();
    _startingNumber = _rng.nextInt(950) + 50;
  }

  int get _currentNumber => _startingNumber - (_step * _subtract);
  int get _expected => _currentNumber - _subtract;

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      return GameInstructionScreen(
        badgeLabel: 'Focus & Calculation',
        badgeIcon: Icons.calculate,
        title: 'Count Backward',
        instructions:
            "You'll start from a number and subtract 7 each time.\n\n"
            'Take your time. There is no rush.',
        demo: MindCheckCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('100', style: TextStyle(fontSize: 22, color: MindCheckColors.accent)),
              Text('  →  '),
              Text('93', style: TextStyle(fontSize: 22, color: MindCheckColors.accent)),
              Text('  →  '),
              Text('86', style: TextStyle(fontSize: 22, color: MindCheckColors.accent)),
            ],
          ),
        ),
        onStart: () {
          setState(() {
            _started = true;
            _sessionStart = DateTime.now();
            _stepStart = DateTime.now();
          });
        },
      );
    }

    return MindCheckScaffold(
      title: 'Count Backward',
      progress: (_step + 1) / _totalSteps,
      trailing: Text('${_step + 1} / $_totalSteps'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Subtract 7 from',
              style: TextStyle(
                color: MindCheckColors.textPrimary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$_currentNumber',
              style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            MindCheckCard(
              child: SizedBox(
                height: 60,
                child: Center(
                  child: Text(
                    _showingFeedback ? '…' : (_input.isEmpty ? '?' : _input),
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: _input.isEmpty
                          ? MindCheckColors.textPrimary.withValues(alpha: 0.2)
                          : MindCheckColors.accent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!_showingFeedback) Expanded(child: _pad()),
          ],
        ),
      ),
    );
  }

  Widget _pad() {
    Widget key(String label, VoidCallback onTap) {
      return Material(
        color: MindCheckColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(label, style: const TextStyle(fontSize: 22)),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (var d = 1; d <= 9; d++)
                key('$d', () => setState(() {
                      if (_input.length < 3) _input += '$d';
                    })),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(child: SizedBox(height: 52, child: key('Clear', () => setState(() => _input = '')))),
            const SizedBox(width: 10),
            Expanded(child: SizedBox(height: 52, child: key('0', () => setState(() { if (_input.length < 3) _input += '0'; })))),
            const SizedBox(width: 10),
            Expanded(child: SizedBox(height: 52, child: key('←', () => setState(() { if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1); })))),
          ],
        ),
        const SizedBox(height: 12),
        MindCheckPrimaryButton(
          label: 'Submit Answer',
          onPressed: _input.isEmpty ? null : _submit,
        ),
      ],
    );
  }

  void _submit() {
    final rt = DateTime.now().difference(_stepStart!).inMilliseconds;
    _reactionTimes.add(rt);
    final ok = int.tryParse(_input) == _expected;
    if (ok) {
      _correct++;
    } else {
      _incorrect++;
    }

    setState(() => _showingFeedback = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_step + 1 >= _totalSteps) {
        final totalSec = DateTime.now().difference(_sessionStart!).inSeconds;
        final avgRt = (_reactionTimes.reduce((a, b) => a + b) / _reactionTimes.length).round();
        Navigator.of(context).pop({
          'totalSteps': _totalSteps,
          'correctSteps': _correct,
          'incorrectSteps': _incorrect,
          'averageReactionTime': avgRt,
          'accuracy': ((_correct / _totalSteps) * 100).round(),
          'totalTime': totalSec,
        });
      } else {
        setState(() {
          _step++;
          _input = '';
          _showingFeedback = false;
          _stepStart = DateTime.now();
        });
      }
    });
  }
}
