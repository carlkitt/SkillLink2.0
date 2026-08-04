import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../services/auth_guard.dart';
import '../../services/api_service.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/profile/profile_header.dart';
import '../../widgets/profile/profile_info_cards.dart';
import '../../widgets/profile/profile_tabs.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;

  const ProfileScreen({required this.userId, super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _profileFuture;
  late Future<List<Map<String, dynamic>>> _postsFuture;
  bool _isFollowing = false;
  bool _followStateInitialized = false;
  bool _followInProgress = false;

  @override
  void initState() {
    super.initState();
    if (!requireAuth(context)) return;
    _loadData();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userId != oldWidget.userId) {
      setState(() {
        _followStateInitialized = false;
        _isFollowing = false;
        _loadData();
      });
    }
  }

  void _loadData() {
    _followStateInitialized = false;
    _isFollowing = false;
    if (widget.userId.isEmpty) {
      final error = StateError('Invalid user id passed to ProfileScreen.');
      _profileFuture = Future.error(error);
      _postsFuture = Future.error(error);
      return;
    }
    _profileFuture = ApiService.fetchUserById(widget.userId);
    _postsFuture = ApiService.fetchUserPosts(widget.userId);
  }

  Future<void> _toggleFollow() async {
    if (_followInProgress) return;
    _followInProgress = true;

    final currentProfile = await _profileFuture;
    final userId = currentProfile['id']?.toString() ?? widget.userId;
    try {
      if (_isFollowing) {
        await ApiService.unfollowUser(userId);
      } else {
        await ApiService.followUser(userId);
      }
      if (!mounted) return;
      setState(() {
        _isFollowing = !_isFollowing;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to update follow status.')),
        );
      }
    } finally {
      _followInProgress = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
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
                    builder: (context, profileSnapshot) {
                      if (profileSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (profileSnapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Failed to load profile',
                                style: TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: () => setState(() => _loadData()),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }

                      final user = profileSnapshot.data ?? {};
                      final userId = user['id']?.toString() ?? widget.userId;
                      final currentUserId = AuthProvider.userId;
                      final isOwnProfile = userId == currentUserId;
                      if (profileSnapshot.connectionState ==
                              ConnectionState.done &&
                          !_followStateInitialized &&
                          profileSnapshot.hasData) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted) return;
                          setState(() {
                            _isFollowing = user['isFollowing'] == true;
                            _followStateInitialized = true;
                          });
                        });
                      }

                      final isWide = constraints.maxWidth >= 1000;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: isWide ? 2 : 1,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    ProfileHeader(
                                      user: user,
                                      isOwnProfile: isOwnProfile,
                                      isFollowing: _isFollowing,
                                      unreadNotifications:
                                          user['unreadNotifications'] as int? ??
                                          0,
                                      pendingRequestsCount:
                                          user['pendingRequestsCount']
                                              as int? ??
                                          0,
                                      onEditProfile: isOwnProfile
                                          ? () async {
                                              final updated =
                                                  await Navigator.of(
                                                    context,
                                                  ).push<bool>(
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          const EditProfileScreen(),
                                                    ),
                                                  );
                                              if (updated == true && mounted) {
                                                setState(_loadData);
                                              }
                                            }
                                          : null,
                                      onMyRequests: isOwnProfile ? () {} : null,
                                      onShareProfile: () {},
                                      onLogout: isOwnProfile
                                          ? () async {
                                              await ApiService.logout();
                                              if (!mounted) return;
                                              Navigator.of(
                                                context,
                                              ).pushReplacement(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const SplashScreen(
                                                        nextRoute: '/welcome',
                                                      ),
                                                ),
                                              );
                                            }
                                          : null,
                                      onFollowToggle: isOwnProfile
                                          ? null
                                          : _toggleFollow,
                                      onMessage: isOwnProfile ? null : () {},
                                    ),
                                    const SizedBox(height: 16),
                                    ProfileInfoCards(
                                      user: user,
                                      isOwnProfile: isOwnProfile,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: isWide ? 4 : 2,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: FutureBuilder<List<Map<String, dynamic>>>(
                                future: _postsFuture,
                                builder: (context, postsSnapshot) {
                                  if (postsSnapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }
                                  if (postsSnapshot.hasError) {
                                    return Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text(
                                            'Failed to load posts',
                                            style: TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          ElevatedButton(
                                            onPressed: () =>
                                                setState(() => _loadData()),
                                            child: const Text('Retry'),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  final posts = postsSnapshot.data ?? [];
                                  final orderedPosts = _sortPinnedFirst(posts);
                                  return ProfileTabs(
                                    posts: orderedPosts,
                                    user: user,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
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

  List<Map<String, dynamic>> _sortPinnedFirst(
    List<Map<String, dynamic>> posts,
  ) {
    final pinned = posts.where((post) => post['pinned'] == true).toList();
    final others = posts.where((post) => post['pinned'] != true).toList();
    return [...pinned, ...others];
  }
}
