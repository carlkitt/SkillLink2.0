import 'package:flutter/material.dart';

import '../../constants.dart';

class ProfileCompletionBar extends StatelessWidget {
  final int percentage;

  const ProfileCompletionBar({required this.percentage, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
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
            Text('$percentage%', style: const TextStyle(color: Colors.white70)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 10,
            backgroundColor: AppColors.surfaceSecondary,
            valueColor: const AlwaysStoppedAnimation(AppColors.accentPrimary),
          ),
        ),
      ],
    );
  }
}
