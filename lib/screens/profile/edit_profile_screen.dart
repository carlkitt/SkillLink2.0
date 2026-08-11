import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';
import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/auth_guard.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/profile/edit_profile_tabs/profile_basic_tab.dart';
import '../../widgets/profile/edit_profile_tabs/profile_location_tab.dart';
import '../../widgets/profile/edit_profile_tabs/profile_personal_tab.dart';
import '../../widgets/profile/edit_profile_tabs/profile_work_skills_tab.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late Future<Map<String, dynamic>> _profileFuture;
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _locationController = TextEditingController();
  final _educationController = TextEditingController();
  final _workController = TextEditingController();
  final _skillsController = TextEditingController();
  final _interestsController = TextEditingController();

  String _avatarUrl = '';
  String _coverUrl = '';
  bool _isSaving = false;
  bool _hasChanges = false;
  int _completion = 0;
  int _selectedIndex = 0;

  static const _tabs = [
    _TabDef('Basic', TablerIcons.user),
    _TabDef('Personal', TablerIcons.notes),
    _TabDef('Location', TablerIcons.map_pin),
    _TabDef('Education', TablerIcons.school),
    _TabDef('Work & Skills', TablerIcons.briefcase),
  ];

  @override
  void initState() {
    super.initState();
    if (!requireAuth(context)) return;
    _profileFuture = _loadProfile();
    _attachListeners();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _educationController.dispose();
    _workController.dispose();
    _skillsController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  void _attachListeners() {
    for (final controller in [
      _nameController,
      _usernameController,
      _bioController,
      _phoneController,
      _emailController,
      _locationController,
      _educationController,
      _workController,
      _skillsController,
      _interestsController,
    ]) {
      controller.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    setState(() {
      _hasChanges = true;
      _completion = _calculateCompletion();
    });
  }

  Future<Map<String, dynamic>> _loadProfile() async {
    final profile = await ApiService.fetchCurrentUser();
    _nameController.text = profile['name']?.toString() ?? '';
    _usernameController.text = profile['username']?.toString() ?? '';
    _bioController.text = profile['bio']?.toString() ?? '';
    _phoneController.text = profile['phone']?.toString() ?? '';
    _emailController.text = profile['email']?.toString() ?? '';
    _locationController.text = profile['location']?.toString() ?? '';
    _educationController.text = profile['education']?.toString() ?? '';
    _workController.text = profile['work']?.toString() ?? '';
    _skillsController.text =
        (profile['skills'] as List<dynamic>?)?.cast<String>().join(', ') ?? '';
    _interestsController.text =
        (profile['interests'] as List<dynamic>?)?.cast<String>().join(', ') ??
        '';
    _avatarUrl = profile['avatarUrl']?.toString() ?? '';
    _coverUrl = profile['coverUrl']?.toString() ?? '';
    _completion = _calculateCompletion();
    _hasChanges = false;
    return profile;
  }

  int _calculateCompletion() {
    final fields = [
      _nameController.text,
      _usernameController.text,
      _bioController.text,
      _phoneController.text,
      _emailController.text,
      _locationController.text,
      _educationController.text,
      _workController.text,
      _skillsController.text,
      _interestsController.text,
      _avatarUrl,
      _coverUrl,
    ];

    final completed = fields.where((value) => value.trim().isNotEmpty).length;
    return ((completed / fields.length) * 100).round();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      final updates = {
        'name': _nameController.text.trim(),
        'username': _usernameController.text.trim(),
        'bio': _bioController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'location': _locationController.text.trim(),
        'education': _educationController.text.trim(),
        'work': _workController.text.trim(),
        'skills': _skillsController.text
            .trim()
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(),
        'interests': _interestsController.text
            .trim()
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(),
        'avatarUrl': _avatarUrl,
        'coverUrl': _coverUrl,
      };

      await ApiService.updateCurrentUser(updates);
      if (!mounted) return;

      setState(() {
        _hasChanges = false;
        _completion = _calculateCompletion();
      });

      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Failed to save profile.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final url = await UploadService.pickAndUploadImage(fromCamera: false);
      setState(() {
        _avatarUrl = url;
        _hasChanges = true;
        _completion = _calculateCompletion();
      });
    } catch (error, stackTrace) {
      debugPrint('Profile photo upload failed: $error');
      debugPrint('$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo upload failed.')),
        );
      }
    }
  }

  Future<void> _pickCoverPhoto() async {
    try {
      final url = await UploadService.pickAndUploadImage(fromCamera: false);
      setState(() {
        _coverUrl = url;
        _hasChanges = true;
        _completion = _calculateCompletion();
      });
    } catch (error, stackTrace) {
      debugPrint('Cover photo upload failed: $error');
      debugPrint('$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cover photo upload failed.')),
        );
      }
    }
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) {
      return true;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfacePrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Discard changes?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'You have unsaved changes. Leave without saving?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    return shouldDiscard == true;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        final narrow = constraints.maxWidth < 560;
        return PopScope(
          canPop: !_hasChanges,
          onPopInvokedWithResult: (bool didPop, Object? result) async {
            if (!didPop) {
              final navigator = Navigator.of(context);
              final shouldDiscard = await _onWillPop();
              if (shouldDiscard && mounted) {
                navigator.pop(false);
              }
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.bgPrimary,
            body: SafeArea(
              child: Row(
                children: [
                  if (!compact)
                    AppNavigation(
                      activeItem: AppNavItem.profile,
                      compact: compact,
                      onItemSelected: _handleNavSelection,
                      onViewProfile: _openProfile,
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        _buildHeader(),
                        Expanded(
                          child: FutureBuilder<Map<String, dynamic>>(
                            future: _profileFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              if (snapshot.hasError) {
                                return Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'Unable to load profile.',
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton(
                                        onPressed: () => setState(
                                          () => _profileFuture = _loadProfile(),
                                        ),
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: CustomScrollView(
                                  key: const ValueKey('edit-profile-body'),
                                  physics: const BouncingScrollPhysics(),
                                  slivers: [
                                    SliverToBoxAdapter(
                                      child: Padding(
                                        padding: EdgeInsets.all(narrow ? 14 : 20),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            _buildCompletionCard(),
                                            const SizedBox(height: 16),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SliverPersistentHeader(
                                      pinned: true,
                                      delegate: _StickyTabBarDelegate(
                                        child: Container(
                                          color: AppColors.bgPrimary,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: narrow ? 14 : 20,
                                            vertical: 8,
                                          ),
                                          child: _buildTabBar(narrow),
                                        ),
                                        height: 64,
                                      ),
                                    ),
                                    SliverToBoxAdapter(
                                      child: Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          narrow ? 14 : 20,
                                          16,
                                          narrow ? 14 : 20,
                                          20,
                                        ),
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          transitionBuilder: (child, animation) =>
                                              FadeTransition(
                                            opacity: animation,
                                            child: SlideTransition(
                                              position: Tween<Offset>(
                                                begin: const Offset(0, 0.02),
                                                end: Offset.zero,
                                              ).animate(animation),
                                              child: child,
                                            ),
                                          ),
                                          child: Container(
                                            key: ValueKey(_selectedIndex),
                                            child: _buildTabContent(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: compact
                ? AppNavigation(
                    activeItem: AppNavItem.profile,
                    useBottomNav: true,
                    onItemSelected: _handleNavSelection,
                    onViewProfile: _openProfile,
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: AppColors.surfacePrimary,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(TablerIcons.arrow_left),
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (await _onWillPop()) {
                navigator.pop(false);
              }
            },
          ),
          const Expanded(
            child: Text(
              'Edit Profile',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentPrimary,
                  disabledBackgroundColor: AppColors.accentPrimary.withOpacity(
                    0.4,
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: _isSaving
                      ? const SizedBox(
                          key: ValueKey('saving'),
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Save',
                          key: ValueKey('save'),
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard() {
    final color = _completion >= 80
        ? const Color(0xFF4ADE80)
        : _completion >= 40
        ? AppColors.highlight
        : const Color(0xFFF87171);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Profile completion',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _completion.toDouble()),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => Text(
                  '${value.round()}%',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 8,
              color: AppColors.surfaceSecondary,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _completion / 100),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: constraints.maxWidth * value.clamp(0.0, 1.0),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.accentPrimary,
                              Color(0xFF6c4fd4),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(bool narrow) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (int i = 0; i < _tabs.length; i++) ...[
            _EditTabChip(
              tab: _tabs[i],
              selected: i == _selectedIndex,
              compact: narrow,
              onTap: () => setState(() => _selectedIndex = i),
            ),
            if (i != _tabs.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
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
        Navigator.of(context).pushReplacementNamed('/post');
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

  Widget _buildTabContent() {
    switch (_selectedIndex) {
      case 0:
        return ProfileBasicTab(
          nameController: _nameController,
          usernameController: _usernameController,
          profilePhotoUrl: _avatarUrl,
          coverPhotoUrl: _coverUrl,
          onPickProfilePhoto: _pickProfilePhoto,
          onPickCoverPhoto: _pickCoverPhoto,
        );
      case 1:
        return ProfilePersonalTab(
          bioController: _bioController,
          phoneController: _phoneController,
          emailController: _emailController,
        );
      case 2:
        return ProfileLocationTab(locationController: _locationController);
      case 3:
        return _buildEducationTab();
      default:
        return ProfileWorkSkillsTab(
          workController: _workController,
          skillsController: _skillsController,
          interestsController: _interestsController,
        );
    }
  }

  Widget _buildEducationTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(TablerIcons.school, size: 16, color: AppColors.textHint),
              SizedBox(width: 8),
              Text(
                'Education',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _educationController,
            style: const TextStyle(color: Colors.white),
            maxLines: 5,
            minLines: 4,
            decoration: InputDecoration(
              hintText: 'Schools, degrees, certifications…',
              hintStyle: const TextStyle(color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.surfaceSecondary,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.accentPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyTabBarDelegate({required this.child, required this.height});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox(
      height: height,
      child: Material(
        color: AppColors.bgPrimary,
        elevation: overlapsContent ? 4 : 0,
        child: child,
      ),
    );
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate != this;
  }
}

class _TabDef {
  final String label;
  final IconData icon;
  const _TabDef(this.label, this.icon);
}

class _EditTabChip extends StatefulWidget {
  final _TabDef tab;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _EditTabChip({
    required this.tab,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  State<_EditTabChip> createState() => _EditTabChipState();
}

class _EditTabChipState extends State<_EditTabChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 12 : 16,
            vertical: widget.compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [AppColors.accentPrimary, Color(0xFF6c4fd4)],
                  )
                : null,
            color: selected ? null : AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.border,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.accentPrimary.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.tab.icon,
                size: 15,
                color: selected ? Colors.white : AppColors.textHint,
              ),
              const SizedBox(width: 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
                child: Text(widget.tab.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
