import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/requests/my_requests_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../services/auth_guard.dart';
import '../../services/api_service.dart';
import '../../widgets/common/ui_effects.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/profile/profile_header.dart';
import '../../widgets/profile/profile_info_cards.dart';
import '../../widgets/profile/profile_tabs.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  final bool showAppNavigation;

  const ProfileScreen({
    required this.userId,
    this.showAppNavigation = true,
    super.key,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _profileFuture;
  late Future<List<Map<String, dynamic>>> _postsFuture;
  bool _isFollowing = false;
  bool _followStateInitialized = false;
  bool _followInProgress = false;

  // Below this width, the two-column profile layout collapses into a
  // single scrolling column so it fits comfortably on small phones.
  static const double _stackedBreakpoint = 760;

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
        final stacked = constraints.maxWidth < _stackedBreakpoint;
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          body: SafeArea(
            child: Row(
              children: [
                if (!compact && widget.showAppNavigation)
                  AppNavigation(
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
                        return _buildProfileSkeleton(stacked);
                      }

                      if (profileSnapshot.hasError) {
                        return _buildErrorState('Failed to load profile');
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

                      final headerColumn = _buildHeaderColumn(
                        user,
                        isOwnProfile,
                      );
                      final postsColumn = _buildPostsColumn(user);

                      if (stacked) {
                        // Keep the top spacer outside the scroll viewport so the
                        // scrollbar stays aligned with the actual content instead of
                        // appearing pulled up by an internal inset.
                        return Column(
                          children: [
                            const SizedBox(height: 12),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  12.0,
                                  0,
                                  12.0,
                                  12.0,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    headerColumn,
                                    const SizedBox(height: 16),
                                    postsColumn,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      final isWide = constraints.maxWidth >= 1000;
                      return Column(
                        children: [
                          const SizedBox(height: 12),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: isWide ? 2 : 1,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12.0,
                                      0,
                                      12.0,
                                      12.0,
                                    ),
                                    child: SingleChildScrollView(
                                      child: headerColumn,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: isWide ? 4 : 2,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12.0,
                                      0,
                                      12.0,
                                      12.0,
                                    ),
                                    child: SingleChildScrollView(
                                      child: postsColumn,
                                    ),
                                  ),
                                ),
                              ],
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
          bottomNavigationBar: compact && widget.showAppNavigation
              ? AppNavigation(
                  activeItem: AppNavItem.profile,
                  useBottomNav: true,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                )
              : null,
        );
      },
    );
  }

  Widget _buildHeaderColumn(Map<String, dynamic> user, bool isOwnProfile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileHeader(
          user: user,
          isOwnProfile: isOwnProfile,
          isFollowing: _isFollowing,
          unreadNotifications: user['unreadNotifications'] as int? ?? 0,
          pendingRequestsCount: user['pendingRequestsCount'] as int? ?? 0,
          onEditProfile: isOwnProfile
              ? () async {
                  final updated = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                  if (updated == true && mounted) {
                    setState(_loadData);
                  }
                }
              : null,
          onMyRequests: isOwnProfile
              ? () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const MyRequestsScreen(),
                    ),
                  );
                }
              : null,
          onShareProfile: () {},
          onLogout: isOwnProfile
              ? () async {
                  await ApiService.logout();
                  if (!mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const SplashScreen(nextRoute: '/welcome'),
                    ),
                  );
                }
              : null,
          onFollowToggle: isOwnProfile ? null : _toggleFollow,
          onMessage: isOwnProfile ? null : () {},
        ),
        const SizedBox(height: 16),
        ProfileInfoCards(user: user, isOwnProfile: isOwnProfile),
      ],
    );
  }

  Widget _buildPostsColumn(Map<String, dynamic> user) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _postsFuture,
      builder: (context, postsSnapshot) {
        if (postsSnapshot.connectionState == ConnectionState.waiting) {
          return _buildPostsSkeleton();
        }
        if (postsSnapshot.hasError) {
          return _buildErrorState('Failed to load posts');
        }

        final posts = postsSnapshot.data ?? [];
        final orderedPosts = _sortPinnedFirst(posts);
        return ProfileTabs(posts: orderedPosts, user: user);
      },
    );
  }

  Widget _buildProfileSkeleton(bool stacked) {
    final skeleton = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        ShimmerBox(
          height: 190,
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        SizedBox(height: 16),
        ShimmerBox(
          height: 96,
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        SizedBox(height: 12),
        ShimmerBox(
          height: 96,
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: stacked
          ? skeleton
          : Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 340, child: skeleton),
            ),
    );
  }

  Widget _buildPostsSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(
        2,
        (_) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: ShimmerBox(
            height: 160,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => setState(() => _loadData()),
            child: const Text('Retry'),
          ),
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
        break;
    }
  }

  void _openProfile() {
    if (ModalRoute.of(context)?.settings.name != '/profile') {
      Navigator.of(context).pushReplacementNamed('/profile');
    }
  }

  List<Map<String, dynamic>> _sortPinnedFirst(
    List<Map<String, dynamic>> posts,
  ) {
    final pinned = posts.where((post) => post['pinned'] == true).toList();
    final others = posts.where((post) => post['pinned'] != true).toList();
    return [...pinned, ...others];
  }
}
