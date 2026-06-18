import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

/// Number of fish shown in the Middle Fish stimulus (8 flankers + 1 target).
const middleFishCount = 9;

/// Index of the target fish (centered above the fixation cross).
const middleFishTargetIndex = 8;

/// Builds left/right directions for all nine fish.
List<bool> middleFishDirections({
  required bool middleFacesRight,
  required bool congruent,
}) {
  if (congruent) return List<bool>.filled(middleFishCount, middleFacesRight);
  final flank = !middleFacesRight;
  return [...List<bool>.filled(middleFishCount - 1, flank), middleFacesRight];
}

/// Responsive layout geometry for the Middle Fish stimulus.
class MiddleFishLayout {
  const MiddleFishLayout({
    required this.fishIconSize,
    required this.crossSize,
    required this.crossTop,
    required this.upperHeight,
  });

  factory MiddleFishLayout.compute(Size size) {
    final w = size.width;
    final h = size.height;

    final crossSize = (min(h * 0.12, w * 0.14)).clamp(48.0, 100.0);
    final crossTop = h / 2 - crossSize / 2;
    final upperHeight = crossTop;
    final cellW = w / 4;
    final cellH = upperHeight / 2;

    return MiddleFishLayout(
      fishIconSize: (min(cellW, cellH) * 0.78).clamp(40.0, 140.0),
      crossSize: crossSize,
      crossTop: crossTop,
      upperHeight: upperHeight,
    );
  }

  final double fishIconSize;
  final double crossSize;
  final double crossTop;
  final double upperHeight;
}

/// Fixation cross with nine fish: four per side region and one above the cross.
class MiddleFishStimulus extends StatelessWidget {
  const MiddleFishStimulus({
    super.key,
    required this.size,
    required this.facesRight,
    this.showFish = true,
    this.showCross = true,
  });

  final Size size;
  final List<bool> facesRight;
  final bool showFish;
  final bool showCross;

  static const _leftRegionIndices = [0, 1, 2, 3];
  static const _rightRegionIndices = [4, 5, 6, 7];

  @override
  Widget build(BuildContext context) {
    final layout = MiddleFishLayout.compute(size);

    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        children: [
          if (showCross)
            Positioned(
              top: layout.crossTop,
              left: 0,
              right: 0,
              height: layout.crossSize,
              child: Center(
                child: GameFixationCross(size: layout.crossSize),
              ),
            ),
          if (showFish)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: layout.upperHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _RegionGrid(
                      indices: _leftRegionIndices,
                      facesRight: facesRight,
                      showFish: showFish,
                      iconSize: layout.fishIconSize,
                    ),
                  ),
                  Expanded(
                    child: _RegionGrid(
                      indices: _rightRegionIndices,
                      facesRight: facesRight,
                      showFish: showFish,
                      iconSize: layout.fishIconSize,
                    ),
                  ),
                ],
              ),
            ),
          if (showFish && facesRight.length > middleFishTargetIndex)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: layout.upperHeight,
              child: Center(
                child: MiddleFishArrow(
                  facesRight: facesRight[middleFishTargetIndex],
                  iconSize: layout.fishIconSize,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 2×2 grid of flanker fish filling one side region (half width × full upper height).
class _RegionGrid extends StatelessWidget {
  const _RegionGrid({
    required this.indices,
    required this.facesRight,
    required this.showFish,
    required this.iconSize,
  });

  final List<int> indices;
  final List<bool> facesRight;
  final bool showFish;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(child: _fishCell(indices[0])),
              Expanded(child: _fishCell(indices[1])),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _fishCell(indices[2])),
              Expanded(child: _fishCell(indices[3])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fishCell(int index) {
    return Center(
      child: showFish && index < facesRight.length
          ? MiddleFishArrow(
              facesRight: facesRight[index],
              iconSize: iconSize,
            )
          : const SizedBox.shrink(),
    );
  }
}

/// Single fish arrow used in the Middle Fish game.
class MiddleFishArrow extends StatelessWidget {
  const MiddleFishArrow({
    super.key,
    required this.facesRight,
    required this.iconSize,
  });

  final bool facesRight;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: facesRight ? 0 : pi,
      child: Icon(
        Icons.arrow_forward,
        size: iconSize,
        color: const Color(0xFF3B82F6),
      ),
    );
  }
}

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
