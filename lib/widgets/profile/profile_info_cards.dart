import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../common/ui_effects.dart';

class ProfileInfoCards extends StatelessWidget {
  final Map<String, dynamic> user;
  final bool isOwnProfile;

  const ProfileInfoCards({
    required this.user,
    required this.isOwnProfile,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final phone = isOwnProfile
        ? user['phone'] as String? ?? 'Not specified'
        : null;
    final currentLocation = user['location'] as String? ?? 'Not specified';
    final skills = (user['skills'] as List<dynamic>?)?.cast<String>() ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeSlideIn(
          index: 1,
          child: _InfoCard(
            title: 'Personal details',
            children: [
              if (phone != null)
                _InfoRow(icon: TablerIcons.phone, label: phone)
              else
                const Text(
                  'Contact details are private',
                  style: TextStyle(color: Colors.white54),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FadeSlideIn(
          index: 2,
          child: _InfoCard(
            title: 'Location',
            children: [
              _InfoRow(
                icon: TablerIcons.map_pin,
                label: 'Lives in $currentLocation',
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FadeSlideIn(
          index: 3,
          child: _InfoCard(
            title: 'Skills',
            children: [
              skills.isNotEmpty
                  ? Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: skills
                          .map(
                            (skill) => Chip(
                              label: Text(
                                skill,
                                style: const TextStyle(color: Colors.white),
                              ),
                              backgroundColor: const Color(0xFF2A2838),
                            ),
                          )
                          .toList(),
                    )
                  : const Text(
                      'No skills added',
                      style: TextStyle(color: Colors.white54),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white54, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
