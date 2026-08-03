import 'package:flutter/material.dart';

class ProfileAvailabilityTab extends StatelessWidget {
  final bool isAvailable;
  final ValueChanged<bool> onAvailabilityChanged;

  const ProfileAvailabilityTab({
    required this.isAvailable,
    required this.onAvailabilityChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1D2A),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Availability', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Text(
                  isAvailable ? 'You are visible to clients' : 'You are currently hidden from clients',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: isAvailable,
                  onChanged: onAvailabilityChanged,
                  title: const Text('Available for work', style: TextStyle(color: Colors.white)),
                  activeColor: const Color(0xFF534AB7),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
