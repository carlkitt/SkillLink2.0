import 'package:flutter/material.dart';

import '../../constants.dart';
import '../common/ui_effects.dart';

class ProfileCompletionBar extends StatelessWidget {
  final int percentage;

  const ProfileCompletionBar({required this.percentage, super.key});

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0, 100);

    return GlassCard(
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profile completion',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: clamped),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => Text(
                  '$value%',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: clamped / 100),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: AppColors.surfaceSecondary,
                valueColor: const AlwaysStoppedAnimation(
                  AppColors.accentPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
