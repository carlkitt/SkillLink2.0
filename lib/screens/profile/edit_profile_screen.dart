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
import '../../widgets/profile/profile_completion_bar.dart';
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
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
    } catch (_) {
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
    } catch (_) {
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
            appBar: AppBar(
              backgroundColor: AppColors.surfacePrimary,
              elevation: 0,
              centerTitle: true,
              title: const Text('Edit Profile'),
              leading: IconButton(
                icon: const Icon(TablerIcons.arrow_left),
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  if (await _onWillPop()) {
                    navigator.pop(false);
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: _isSaving ? Colors.white38 : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: Row(
                children: [
                  AppNavRail(
                    activeItem: AppNavItem.profile,
                    compact: compact,
                    onItemSelected: _handleNavSelection,
                    onViewProfile: _openProfile,
                  ),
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

                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ProfileCompletionBar(percentage: _completion),
                              const SizedBox(height: 18),
                              _buildTabBar(),
                              const SizedBox(height: 18),
                              Expanded(child: _buildTabContent()),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        break;
      case AppNavItem.nearby:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const NearbyScreen()),
        );
        break;
      case AppNavItem.post:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
        );
        break;
      case AppNavItem.messages:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MessagesScreen()),
        );
        break;
      case AppNavItem.profile:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const EditProfileScreen()),
        );
        break;
    }
  }

  void _openProfile() {
    final userId = AuthProvider.userId ?? '';
    if (userId.isEmpty) {
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)));
  }

  Widget _buildTabBar() {
    const tabs = [
      'Basic',
      'Personal',
      'Location',
      'Education',
      'Work & Skills',
    ];
    return ToggleButtons(
      isSelected: List.generate(
        tabs.length,
        (index) => index == _selectedIndex,
      ),
      onPressed: (index) => setState(() => _selectedIndex = index),
      borderRadius: BorderRadius.circular(16),
      selectedColor: Colors.white,
      color: Colors.white70,
      fillColor: AppColors.accentPrimary,
      constraints: const BoxConstraints(minHeight: 42, minWidth: 100),
      children: tabs.map((label) => Text(label)).toList(),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedIndex) {
      case 0:
        return SingleChildScrollView(
          child: ProfileBasicTab(
            nameController: _nameController,
            usernameController: _usernameController,
            profilePhotoUrl: _avatarUrl,
            coverPhotoUrl: _coverUrl,
            onPickProfilePhoto: _pickProfilePhoto,
            onPickCoverPhoto: _pickCoverPhoto,
          ),
        );
      case 1:
        return SingleChildScrollView(
          child: ProfilePersonalTab(
            bioController: _bioController,
            phoneController: _phoneController,
            emailController: _emailController,
          ),
        );
      case 2:
        return SingleChildScrollView(
          child: ProfileLocationTab(locationController: _locationController),
        );
      case 3:
        return SingleChildScrollView(child: _buildEducationTab());
      default:
        return SingleChildScrollView(
          child: ProfileWorkSkillsTab(
            workController: _workController,
            skillsController: _skillsController,
            interestsController: _interestsController,
          ),
        );
    }
  }

  Widget _buildEducationTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Education',
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _educationController,
          style: const TextStyle(color: Colors.white),
          maxLines: 4,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1E1D2A),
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
