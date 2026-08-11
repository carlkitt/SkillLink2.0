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
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 520;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionLabel('Profile picture'),
            const SizedBox(height: 12),
            _AvatarPicker(
              imageUrl: profilePhotoUrl,
              onPick: onPickProfilePhoto,
              size: narrow ? 84.0 : 100.0,
            ),
            const SizedBox(height: 28),
            _buildSectionLabel('Cover photo'),
            const SizedBox(height: 12),
            _CoverPicker(
              imageUrl: coverPhotoUrl,
              onPick: onPickCoverPhoto,
              height: narrow ? 130.0 : 180.0,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textHint,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _AvatarPicker extends StatefulWidget {
  final String imageUrl;
  final VoidCallback onPick;
  final double size;

  const _AvatarPicker({
    required this.imageUrl,
    required this.onPick,
    required this.size,
  });

  @override
  State<_AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<_AvatarPicker> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onPick,
          child: AnimatedScale(
            scale: _pressed ? 0.95 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.accentPrimary.withOpacity(0.6),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentPrimary.withOpacity(0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: widget.imageUrl.isNotEmpty
                          ? Image.network(
                              widget.imageUrl,
                              fit: BoxFit.cover,
                              frameBuilder:
                                  (
                                    context,
                                    child,
                                    frame,
                                    wasSynchronouslyLoaded,
                                  ) {
                                    if (wasSynchronouslyLoaded) return child;
                                    return AnimatedOpacity(
                                      opacity: frame == null ? 0 : 1,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeOut,
                                      child: child,
                                    );
                                  },
                              errorBuilder: (_, __, ___) => _placeholder(),
                            )
                          : _placeholder(),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accentPrimary,
                        border: Border.all(
                          color: AppColors.bgPrimary,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        TablerIcons.camera,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton(
                onPressed: widget.onPick,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Upload Photo'),
              ),
              const SizedBox(height: 6),
              const Text(
                'Square image, at least 400×400px',
                style: TextStyle(color: AppColors.textHint, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.surfaceSecondary,
      child: const Center(
        child: Icon(TablerIcons.user, color: Colors.white24, size: 32),
      ),
    );
  }
}

class _CoverPicker extends StatefulWidget {
  final String imageUrl;
  final VoidCallback onPick;
  final double height;

  const _CoverPicker({
    required this.imageUrl,
    required this.onPick,
    required this.height,
  });

  @override
  State<_CoverPicker> createState() => _CoverPickerState();
}

class _CoverPickerState extends State<_CoverPicker> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MouseRegion(
          onEnter: (_) => setState(() => _hovering = true),
          onExit: (_) => setState(() => _hovering = false),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: widget.imageUrl.isNotEmpty
                        ? Image.network(
                            widget.imageUrl,
                            key: ValueKey(widget.imageUrl),
                            fit: BoxFit.cover,
                            frameBuilder:
                                (
                                  context,
                                  child,
                                  frame,
                                  wasSynchronouslyLoaded,
                                ) {
                                  if (wasSynchronouslyLoaded) return child;
                                  return AnimatedOpacity(
                                    opacity: frame == null ? 0 : 1,
                                    duration: const Duration(milliseconds: 300),
                                    child: child,
                                  );
                                },
                            errorBuilder: (_, __, ___) => _placeholder(),
                          )
                        : _placeholder(),
                  ),
                  // bottom gradient so the button never fights busy imagery
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.55),
                        ],
                        stops: const [0.55, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 180),
                      scale: _hovering ? 1.03 : 1.0,
                      child: ElevatedButton.icon(
                        onPressed: widget.onPick,
                        icon: const Icon(TablerIcons.photo_edit, size: 16),
                        label: const Text('Change Cover'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surfacePrimary.withOpacity(
                            0.9,
                          ),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Recommended 1200×400px',
          style: TextStyle(color: AppColors.textHint, fontSize: 11),
        ),
      ],
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.surfaceSecondary,
      child: const Center(
        child: Icon(TablerIcons.photo, color: Colors.white24, size: 40),
      ),
    );
  }
}
