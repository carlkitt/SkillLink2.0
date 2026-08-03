import 'package:flutter/material.dart';

import '../../../constants.dart';
import 'profile_photos_tab.dart';

class ProfileBasicTab extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController usernameController;
  final String profilePhotoUrl;
  final String coverPhotoUrl;
  final VoidCallback onPickProfilePhoto;
  final VoidCallback onPickCoverPhoto;

  const ProfileBasicTab({
    required this.nameController,
    required this.usernameController,
    required this.profilePhotoUrl,
    required this.coverPhotoUrl,
    required this.onPickProfilePhoto,
    required this.onPickCoverPhoto,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfilePhotosTab(
          profilePhotoUrl: profilePhotoUrl,
          coverPhotoUrl: coverPhotoUrl,
          onPickProfilePhoto: onPickProfilePhoto,
          onPickCoverPhoto: onPickCoverPhoto,
        ),
        const SizedBox(height: 22),
        _buildField(label: 'Full Name', controller: nameController),
        const SizedBox(height: 18),
        _buildField(
          label: 'Username',
          controller: usernameController,
          prefixText: '@',
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    String? prefixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixText: prefixText,
            prefixStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: AppColors.surfaceSecondary,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
