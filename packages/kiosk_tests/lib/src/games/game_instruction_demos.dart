import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kiosk_mindcheck_ui/kiosk_mindcheck_ui.dart';

import 'game_widgets.dart';

/// Animated fixation cross pulse for instruction demos.
class PulsingFixationDemo extends StatefulWidget {
  const PulsingFixationDemo({super.key});

  @override
  State<PulsingFixationDemo> createState() => _PulsingFixationDemoState();
}

class _PulsingFixationDemoState extends State<PulsingFixationDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: 0.55 + _controller.value * 0.45,
          child: child,
        );
      },
      child: const Center(child: GameFixationCross(size: 48)),
    );
  }
}

/// Fish scattered above a fixation cross (left/right only).
class MiddleFishDemoPanel extends StatelessWidget {
  const MiddleFishDemoPanel({
    super.key,
    required this.congruent,
    required this.middleFacesRight,
    this.showTapHints = false,
  });

  final bool congruent;
  final bool middleFacesRight;
  final bool showTapHints;

  @override
  Widget build(BuildContext context) {
    final middle = middleFacesRight;
    final dirs = middleFishDirections(
      middleFacesRight: middle,
      congruent: congruent,
    );

    return MindCheckCard(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const demoHeight = 280.0;
          return SizedBox(
            height: demoHeight,
            width: constraints.maxWidth,
            child: Stack(
              alignment: Alignment.center,
              children: [
                MiddleFishStimulus(
                  size: Size(constraints.maxWidth, demoHeight),
                  facesRight: dirs,
                ),
                if (showTapHints)
                  const Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(Icons.touch_app, color: MindCheckColors.accent),
                        Icon(Icons.touch_app, color: MindCheckColors.accent),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Looping middle-fish stimulus demo.
class MiddleFishAnimatedDemo extends StatefulWidget {
  const MiddleFishAnimatedDemo({super.key, required this.incongruent});

  final bool incongruent;

  @override
  State<MiddleFishAnimatedDemo> createState() => _MiddleFishAnimatedDemoState();
}

class _MiddleFishAnimatedDemoState extends State<MiddleFishAnimatedDemo> {
  var _visible = false;

  @override
  void initState() {
    super.initState();
    _loop();
  }

  Future<void> _loop() async {
    while (mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() => _visible = true);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() => _visible = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0.25,
      duration: const Duration(milliseconds: 150),
      child: MiddleFishDemoPanel(
        congruent: !widget.incongruent,
        middleFacesRight: widget.incongruent,
        showTapHints: _visible,
      ),
    );
  }
}

/// Two-tap pulsing tap target demo.
class TwoTapAnimatedDemo extends StatefulWidget {
  const TwoTapAnimatedDemo({super.key});

  @override
  State<TwoTapAnimatedDemo> createState() => _TwoTapAnimatedDemoState();
}

class _TwoTapAnimatedDemoState extends State<TwoTapAnimatedDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MindCheckCard(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final scale = 1 + sin(_controller.value * 2 * pi) * 0.08;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Icon(
                  Icons.touch_app,
                  size: 64,
                  color: MindCheckColors.accent.withValues(
                    alpha: 0.65 + _controller.value * 0.35,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text('👆', style: TextStyle(fontSize: 28)),
            ],
          );
        },
      ),
    );
  }
}

/// Lucky treasure chest choice demo with highlight animation.
class LuckyDoorAnimatedDemo extends StatefulWidget {
  const LuckyDoorAnimatedDemo({super.key});

  @override
  State<LuckyDoorAnimatedDemo> createState() => _LuckyDoorAnimatedDemoState();
}

class _LuckyDoorAnimatedDemoState extends State<LuckyDoorAnimatedDemo> {
  var _highlightLeft = true;

  @override
  void initState() {
    super.initState();
    _loop();
  }

  Future<void> _loop() async {
    while (mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() => _highlightLeft = !_highlightLeft);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MindCheckCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _DemoDoor(label: '1', highlighted: _highlightLeft),
          const SizedBox(width: 32),
          _DemoDoor(label: '2', highlighted: !_highlightLeft),
        ],
      ),
    );
  }
}

class _DemoDoor extends StatelessWidget {
  const _DemoDoor({required this.label, required this.highlighted});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 72,
      height: 100,
      decoration: BoxDecoration(
        color: highlighted
            ? MindCheckColors.accent
            : MindCheckColors.textPrimary.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inventory_2, color: Colors.white, size: 36),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
