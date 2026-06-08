import 'package:flutter/material.dart';

import '../mindcheck_colors.dart';

class MindCheckBadge extends StatelessWidget {
  const MindCheckBadge({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            MindCheckColors.accent.withValues(alpha: 0.15),
            MindCheckColors.accent.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: MindCheckColors.accent),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: const TextStyle(
              color: MindCheckColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
