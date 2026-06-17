import 'package:flutter/material.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

/// Central fixation cross shown during cognitive game cues.
class GameFixationCross extends StatelessWidget {
  const GameFixationCross({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      '+',
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w300,
        color: MindCheckColors.textPrimary,
      ),
    );
  }
}

/// Ten-slot accuracy bar with smiley faces (rounded to nearest 10%).
class GameAccuracyBar extends StatelessWidget {
  const GameAccuracyBar({super.key, required this.accuracyPercent});

  final int accuracyPercent;

  @override
  Widget build(BuildContext context) {
    final filled = (accuracyPercent / 10).round().clamp(0, 10);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 10; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Container(
              width: 28,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(
                  color: MindCheckColors.textPrimary.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(6),
                color: Colors.white.withValues(alpha: 0.5),
              ),
              child: Text(
                i < filled ? '🙂' : '',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
      ],
    );
  }
}

/// Brief correct/incorrect face feedback.
class GameFaceFeedback extends StatelessWidget {
  const GameFaceFeedback({super.key, required this.correct});

  final bool correct;

  @override
  Widget build(BuildContext context) {
    return Text(
      correct ? '🙂' : '🙁',
      style: const TextStyle(fontSize: 72),
    );
  }
}
