import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../../constants.dart';

class ProfilePhotosTab extends StatelessWidget {
  final String profilePhotoUrl;
  final String coverPhotoUrl;
  final VoidCallback onPickProfilePhoto;
  final VoidCallback onPickCoverPhoto;

  const ProfilePhotosTab({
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
        _buildPhotoCard(
          context: context,
          label: 'Profile photo',
          imageUrl: profilePhotoUrl,
          onPick: onPickProfilePhoto,
        ),
        const SizedBox(height: 20),
        _buildPhotoCard(
          context: context,
          label: 'Cover photo',
          imageUrl: coverPhotoUrl,
          onPick: onPickCoverPhoto,
        ),
      ],
    );
  }

  Widget _buildPhotoCard({
    required BuildContext context,
    required String label,
    required String imageUrl,
    required VoidCallback onPick,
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
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                height: 180,
                width: double.infinity,
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholder(),
                      )
                    : _buildPlaceholder(),
              ),
              Positioned(
                bottom: 12,
                child: ElevatedButton(
                  onPressed: onPick,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Change photo'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.surfaceSecondary,
      child: const Center(
        child: Icon(TablerIcons.camera, color: Colors.white24, size: 48),
      ),
    );
  }
}
