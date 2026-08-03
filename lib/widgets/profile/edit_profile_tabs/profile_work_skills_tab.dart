import 'package:flutter/material.dart';

class ProfileWorkSkillsTab extends StatelessWidget {
  final TextEditingController workController;
  final TextEditingController skillsController;
  final TextEditingController interestsController;

  const ProfileWorkSkillsTab({
    required this.workController,
    required this.skillsController,
    required this.interestsController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildField(label: 'Current Work', controller: workController, hint: 'Your current role or company'),
        const SizedBox(height: 16),
        _buildField(label: 'Skills', controller: skillsController, hint: 'Separate with commas'),
        const SizedBox(height: 16),
        _buildField(label: 'Interests', controller: interestsController, hint: 'Separate with commas'),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white24),
            filled: true,
            fillColor: const Color(0xFF1E1D2A),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}
