import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../services/auth_guard.dart';
import '../../widgets/common/glass_container.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/post/location_picker_panel.dart';
import '../../widgets/post/post_preview_panel.dart';
import '../../widgets/post/post_type_selector.dart';

// ---------- Shared palette (matches app-wide dark theme) ----------
const _bg = Color(0xFF0D0C14);
const _panel = Color(0xFF16151F);
const _border = Color(0xFF2A2838);
const _accent = Color(0xFF6C5DD3);
const _accentLight = Color(0xFF8D80FF);
const _muted = Color(0xFF9B98AC);

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({Key? key, this.showAppNavigation = true})
    : super(key: key);

  final bool showAppNavigation;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String? _selectedPostType;
  final List<String> _tags = [];
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final List<String> _imageUrls = [];
  Map<String, double>? _location;
  String? _typeError;
  bool _isSubmitting = false;
  bool _isUploading = false;
  String? _uploadError;

  static const int _sectionCount = 5;

  late final AnimationController _entrance;
  late final List<Animation<double>> _sectionAnimations;

  bool get _requiresLocation {
    return _selectedPostType == 'Wanted Post' || _selectedPostType == 'Shop';
  }

  @override
  void initState() {
    super.initState();
    if (!requireAuth(context)) return;

    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Built once, up front — never recreated on rebuild, so no listeners
    // ever leak onto `_entrance`.
    _sectionAnimations = List.generate(_sectionCount, (index) {
      final start = (index / _sectionCount) * 0.6;
      final end = (start + 0.4).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _entrance,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );
    });

    _entrance.forward();
  }

  @override
  void dispose() {
    _tagController.dispose();
    _messageController.dispose();
    _entrance.dispose();
    super.dispose();
  }

  // Staggered fade + slide-up wrapper for each section.
  Widget _animatedSection(int index, int total, Widget child) {
    final animation = _sectionAnimations[index];
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, cachedChild) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, (1 - animation.value) * 18),
            child: cachedChild,
          ),
        );
      },
    );
  }

  Future<void> _pickImage(bool fromCamera) async {
    try {
      setState(() {
        _uploadError = null;
        _isUploading = true;
      });
      final secureUrl = await UploadService.pickAndUploadImage(
        fromCamera: fromCamera,
      );
      setState(() {
        _imageUrls.add(secureUrl);
      });
    } catch (error) {
      setState(() {
        _uploadError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isEmpty) return;
    if (_tags.contains(tag)) {
      _tagController.clear();
      return;
    }
    setState(() {
      _tags.add(tag);
      _tagController.clear();
    });
  }

  void _pickLocation() async {
    final pinned = await showGeneralDialog<Map<String, double>>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Pin location',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, anim1, anim2) =>
          _LocationPickerDialog(initialLocation: _location),
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(
          parent: anim1,
          curve: Curves.easeOutBack,
        );
        return Opacity(
          opacity: anim1.value.clamp(0, 1),
          child: Transform.scale(
            scale: 0.9 + (0.1 * curved.value),
            child: child,
          ),
        );
      },
    );

    if (pinned != null) {
      setState(() {
        _location = pinned;
      });
    }
  }

  Future<void> _submitPost() async {
    if (_selectedPostType == null) {
      setState(() {
        _typeError = 'Please select a post type.';
      });
      return;
    }

    if (_requiresLocation && _location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please pin a location for this post type.'),
          backgroundColor: _panel,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _typeError = null;
    });

    try {
      await ApiService.createPost(
        type: _selectedPostType!,
        tags: _tags,
        message: _messageController.text.trim(),
        imageUrls: _imageUrls,
        location: _location,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post created successfully.'),
            backgroundColor: _accent,
          ),
        );
        setState(() {
          _selectedPostType = null;
          _tags.clear();
          _messageController.clear();
          _imageUrls.clear();
          _location = null;
        });
        _entrance
          ..reset()
          ..forward();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create post: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isPhone = width < 640;
    final isNarrow = width < 900;
    final showNavRail = width >= 640;
    final horizontalPad = isPhone ? 16.0 : 24.0;

    final mainContent = _buildMainForm(isPhone: isPhone);
    final sidePanel = _buildSidePanel();

    Widget content;
    if (isNarrow) {
      // Phone & tablet: single scrollable column, form first,
      // location + preview follow naturally underneath.
      content = SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [mainContent, const SizedBox(height: 24), sidePanel],
        ),
      );
    } else {
      // Desktop / wide tablet: two independently scrolling columns
      // side by side.
      content = Padding(
        padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: SingleChildScrollView(child: mainContent)),
            const SizedBox(width: 24),
            Expanded(flex: 1, child: SingleChildScrollView(child: sidePanel)),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: _bg,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.9, -1),
            radius: 1.4,
            colors: [Color(0xFF211D3A), _bg],
            stops: [0, 0.6],
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              if (showNavRail && widget.showAppNavigation)
                AppNavigation(
                  activeItem: AppNavItem.post,
                  compact: isNarrow,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                ),
              Expanded(child: content),
            ],
          ),
        ),
      ),
      bottomNavigationBar: !showNavRail && widget.showAppNavigation
          ? AppNavigation(
              activeItem: AppNavItem.post,
              useBottomNav: true,
              onItemSelected: _handleNavSelection,
              onViewProfile: _openProfile,
            )
          : null,
    );
  }

  Widget _buildMainForm({required bool isPhone}) {
    const totalSections = 5;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _animatedSection(
            0,
            totalSections,
            _SectionCard(
              title: 'Post type',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PostTypeSelector(
                    selectedType: _selectedPostType,
                    onTypeSelected: (type) {
                      setState(() {
                        _selectedPostType = type;
                        _typeError = null;
                        if (!_requiresLocation) {
                          _location = null;
                        }
                      });
                    },
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    child: _typeError == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.redAccent,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _typeError!,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _animatedSection(
            1,
            totalSections,
            _SectionCard(
              title: 'Skills / tags',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _DarkField(
                          controller: _tagController,
                          hint: 'Add skill or tag',
                          onSubmitted: (_) => _addTag(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _PulseIconButton(onTap: _addTag, icon: Icons.add),
                    ],
                  ),
                  if (_tags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      alignment: Alignment.topLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _tags
                            .map(
                              (tag) => _AnimatedTagChip(
                                key: ValueKey(tag),
                                label: tag,
                                onDeleted: () =>
                                    setState(() => _tags.remove(tag)),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _animatedSection(
            2,
            totalSections,
            _SectionCard(
              title: 'What are you sharing?',
              child: TextFormField(
                controller: _messageController,
                minLines: isPhone ? 5 : 7,
                maxLines: isPhone ? 8 : 12,
                style: const TextStyle(color: Colors.white, height: 1.4),
                decoration: InputDecoration(
                  hintText:
                      'Share details about your skill, request, or update…',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.04),
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: _accentLight,
                      width: 1.4,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a message.';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _animatedSection(
            3,
            totalSections,
            _SectionCard(
              title: 'Photos',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _MediaButton(
                          icon: Icons.photo_outlined,
                          label: 'Gallery',
                          loading: _isUploading,
                          onTap: () => _pickImage(false),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MediaButton(
                          icon: Icons.camera_alt_outlined,
                          label: 'Camera',
                          loading: _isUploading,
                          onTap: () => _pickImage(true),
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    child: _uploadError == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              _uploadError!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 13,
                              ),
                            ),
                          ),
                  ),
                  if (_imageUrls.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1,
                          ),
                      itemCount: _imageUrls.length,
                      itemBuilder: (context, index) => _AnimatedThumbnail(
                        key: ValueKey(_imageUrls[index]),
                        url: _imageUrls[index],
                        onRemove: () =>
                            setState(() => _imageUrls.removeAt(index)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _animatedSection(
            4,
            totalSections,
            _AnimatedSubmitButton(
              isSubmitting: _isSubmitting,
              onTap: _isSubmitting ? null : _submitPost,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidePanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocationPickerPanel(
          requiresLocation: _requiresLocation,
          location: _location,
          onPickLocation: _pickLocation,
        ),
        const SizedBox(height: 20),
        PostPreviewPanel(
          postType: _selectedPostType,
          message: _messageController.text.trim(),
        ),
      ],
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case AppNavItem.nearby:
        Navigator.of(context).pushReplacementNamed('/nearby');
        break;
      case AppNavItem.post:
        break;
      case AppNavItem.messages:
        Navigator.of(context).pushReplacementNamed('/messages');
        break;
      case AppNavItem.profile:
        Navigator.of(context).pushReplacementNamed('/profile');
        break;
    }
  }

  void _openProfile() {
    Navigator.of(context).pushReplacementNamed('/profile');
  }
}

// ---------------------------------------------------------------------------
// Reusable pieces
// ---------------------------------------------------------------------------

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 20,
      blur: 14,
      color: Colors.white.withOpacity(0.035),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15.5,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _DarkField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;

  const _DarkField({
    required this.controller,
    required this.hint,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _accentLight, width: 1.4),
        ),
      ),
      onFieldSubmitted: onSubmitted,
    );
  }
}

/// Small circular icon button that gently pulses/scales on tap.
class _PulseIconButton extends StatefulWidget {
  final VoidCallback onTap;
  final IconData icon;

  const _PulseIconButton({required this.onTap, required this.icon});

  @override
  State<_PulseIconButton> createState() => _PulseIconButtonState();
}

class _PulseIconButtonState extends State<_PulseIconButton> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.88),
      onTapUp: (_) {
        setState(() => _scale = 1);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _scale = 1),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          height: 54,
          width: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_accent, _accentLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(widget.icon, color: Colors.white),
        ),
      ),
    );
  }
}

class _AnimatedTagChip extends StatefulWidget {
  final String label;
  final VoidCallback onDeleted;

  const _AnimatedTagChip({
    Key? key,
    required this.label,
    required this.onDeleted,
  }) : super(key: key);

  @override
  State<_AnimatedTagChip> createState() => _AnimatedTagChipState();
}

class _AnimatedTagChipState extends State<_AnimatedTagChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
      child: Chip(
        label: Text(widget.label, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.white.withOpacity(0.06),
        deleteIconColor: _accentLight,
        onDeleted: widget.onDeleted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: _accent.withOpacity(0.4)),
        ),
      ),
    );
  }
}

class _MediaButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool loading;
  final VoidCallback onTap;

  const _MediaButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  @override
  State<_MediaButton> createState() => _MediaButtonState();
}

class _MediaButtonState extends State<_MediaButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.loading ? null : widget.onTap,
      onTapDown: widget.loading ? null : (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(widget.label, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedThumbnail extends StatefulWidget {
  final String url;
  final VoidCallback onRemove;

  const _AnimatedThumbnail({
    Key? key,
    required this.url,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<_AnimatedThumbnail> createState() => _AnimatedThumbnailState();
}

class _AnimatedThumbnailState extends State<_AnimatedThumbnail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              widget.url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: _panel,
                  child: const Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _accentLight,
                      ),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stack) => Container(
                color: _panel,
                child: const Icon(Icons.broken_image, color: _muted),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: widget.onRemove,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSubmitButton extends StatefulWidget {
  final bool isSubmitting;
  final VoidCallback? onTap;

  const _AnimatedSubmitButton({
    required this.isSubmitting,
    required this.onTap,
  });

  @override
  State<_AnimatedSubmitButton> createState() => _AnimatedSubmitButtonState();
}

class _AnimatedSubmitButtonState extends State<_AnimatedSubmitButton> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _scale = 0.97),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _scale = 1);
              widget.onTap!();
            },
      onTapCancel: () => setState(() => _scale = 1),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isSubmitting
                  ? [_border, _border]
                  : [_accent, _accentLight],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: widget.isSubmitting
                ? []
                : [
                    BoxShadow(
                      color: _accent.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: widget.isSubmitting
                ? const SizedBox(
                    key: ValueKey('loading'),
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Post',
                    key: ValueKey('label'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _LocationPickerDialog extends StatefulWidget {
  final Map<String, double>? initialLocation;

  const _LocationPickerDialog({Key? key, this.initialLocation})
    : super(key: key);

  @override
  State<_LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<_LocationPickerDialog> {
  late MapController _mapController;
  late double _lat;
  late double _lng;
  late TextEditingController _searchController;
  String? _addressLabel;
  bool _isLoadingLocation = false;
  bool _isSearching = false;
  DateTime? _lastReverseGeocodeTime;

  bool get _canUseGeocoding {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  @override
  void initState() {
    super.initState();
    _lat = widget.initialLocation?['lat'] ?? 14.5995;
    _lng = widget.initialLocation?['lng'] ?? 120.9842;
    _mapController = MapController();
    _searchController = TextEditingController();
    _initializeLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    if (_canUseGeocoding) {
      await _reverseGeocodeLocation(_lat, _lng);
    }
  }

  Future<void> _reverseGeocodeLocation(double lat, double lng) async {
    if (!_canUseGeocoding) {
      return;
    }

    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final addressParts =
            [
                  place.subLocality,
                  place.locality,
                  place.administrativeArea,
                  place.country,
                  place.street,
                ]
                .where((part) => part != null && part.isNotEmpty)
                .cast<String>()
                .toList();
        final address = addressParts.join(', ');
        if (mounted) {
          setState(() => _addressLabel = address.isEmpty ? null : address);
        }
      }
    } catch (e) {
      debugPrint('Reverse geocoding error: $e');
    }
  }

  Future<void> _onMapPositionChanged(
    MapPosition position,
    bool hasGesture,
  ) async {
    if (!hasGesture) return;

    final center = _mapController.center;
    _lat = center.latitude;
    _lng = center.longitude;

    final now = DateTime.now();
    if (_canUseGeocoding &&
        (_lastReverseGeocodeTime == null ||
            now.difference(_lastReverseGeocodeTime!).inMilliseconds > 800)) {
      _lastReverseGeocodeTime = now;
      await _reverseGeocodeLocation(_lat, _lng);
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _handleMapTap(TapPosition tapPosition, LatLng point) {
    _updateSelectedLocation(point);
  }

  Future<void> _updateSelectedLocation(LatLng point) async {
    _lat = point.latitude;
    _lng = point.longitude;

    final zoom = _mapController.zoom ?? 15;
    _mapController.move(point, zoom);

    if (_canUseGeocoding) {
      await _reverseGeocodeLocation(_lat, _lng);
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Location permission denied. Please enable it in settings.',
              ),
              backgroundColor: Color(0xFFE34F4F),
            ),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      _lat = position.latitude;
      _lng = position.longitude;

      if (mounted) {
        _mapController.move(LatLng(_lat, _lng), 15);
        if (_canUseGeocoding) {
          await _reverseGeocodeLocation(_lat, _lng);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not get location: $e'),
            backgroundColor: const Color(0xFFE34F4F),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _isSearching = true);
    try {
      final locations = await locationFromAddress(query);
      if (locations.isNotEmpty && mounted) {
        final location = locations.first;
        _lat = location.latitude;
        _lng = location.longitude;
        _mapController.move(LatLng(_lat, _lng), 14);
        if (_canUseGeocoding) {
          await _reverseGeocodeLocation(_lat, _lng);
        }
        _searchController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location not found: $e'),
            backgroundColor: const Color(0xFFE34F4F),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.place_outlined, color: _accentLight),
                      SizedBox(width: 8),
                      Text(
                        'Pin location',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Search or drag the map to pin a location.',
                    style: TextStyle(color: _muted, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  // Search bar
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search place or address…',
                      hintStyle: const TextStyle(color: Color(0xFF6E6B80)),
                      filled: true,
                      fillColor: _bg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: _isSearching
                          ? const Padding(
                              padding: EdgeInsets.all(8),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _accentLight,
                                ),
                              ),
                            )
                          : (_searchController.text.isNotEmpty
                                ? GestureDetector(
                                    onTap: () {
                                      _searchLocation(_searchController.text);
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.search,
                                        color: _accentLight,
                                      ),
                                    ),
                                  )
                                : null),
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: _searchLocation,
                  ),
                  const SizedBox(height: 12),
                  // Current location button
                  SizedBox(
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingLocation
                          ? null
                          : _useCurrentLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLoadingLocation ? _border : _accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: _isLoadingLocation
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.my_location, size: 18),
                      label: Text(
                        _isLoadingLocation
                            ? 'Getting location…'
                            : 'Use my location',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Map with center pin overlay
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 320,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: LatLng(_lat, _lng),
                        initialZoom: 15,
                        onPositionChanged: _onMapPositionChanged,
                        onTap: _handleMapTap,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.all,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c'],
                          maxNativeZoom: 19,
                          maxZoom: 19,
                        ),
                      ],
                    ),
                    const IgnorePointer(
                      child: Align(
                        alignment: Alignment.center,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 20),
                          child: Icon(
                            Icons.location_on,
                            color: Color(0xFF6C5DD3),
                            size: 44,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Address label and coordinates
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_addressLabel != null) ...[
                    Text(
                      _addressLabel!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    '${_lat.toStringAsFixed(6)}, ${_lng.toStringAsFixed(6)}',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            // Center pin indicator
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on, color: _accent, size: 20),
                  const SizedBox(width: 6),
                  const Text(
                    'Drag map to adjust pin',
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            // Action buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: _muted),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop({'lat': _lat, 'lng': _lng});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
