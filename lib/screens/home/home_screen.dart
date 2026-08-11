import 'package:flutter/material.dart';
import '../../models/post.dart';
import '../../providers/auth_provider.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/api_service.dart';
import '../../services/auth_guard.dart';
import '../../widgets/common/ui_effects.dart';
import '../../widgets/feed/post_card.dart';
import '../../widgets/home/trending_skills_widget.dart';
import '../../widgets/home/people_you_may_know_widget.dart';
import '../../widgets/home/recent_activity_widget.dart';
import '../../widgets/navigation/app_nav_rail.dart';

class _Breakpoints {
  // Below this, the persistent sidebar gives way to bottom nav and the
  // right-hand widgets column is dropped entirely.
  static const compact = 1000.0;
  // Below this, tighten padding/spacing further for phone-sized screens.
  static const mobile = 480.0;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key, this.showAppNavigation = true}) : super(key: key);

  final bool showAppNavigation;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Post>> _postsFuture;

  @override
  void initState() {
    super.initState();
    // Prevent running the posts fetch when the user is not authenticated.
    if (!requireAuth(context)) return;
    _postsFuture = _loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < _Breakpoints.compact;
        final isMobile = constraints.maxWidth < _Breakpoints.mobile;
        final feedPadding = isMobile ? 10.0 : 12.0;

        return Scaffold(
          backgroundColor: const Color(0xFF0D0C14),
          body: SafeArea(
            child: Row(
              children: [
                if (!compact && widget.showAppNavigation)
                  AppNavigation(
                    activeItem: AppNavItem.home,
                    compact: compact,
                    onItemSelected: _handleNavSelection,
                    onViewProfile: _openProfile,
                  ),
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      // Keep the feed a comfortable reading width instead of
                      // stretching cards edge-to-edge on wide windows.
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Padding(
                        padding: EdgeInsets.all(feedPadding),
                        child: FutureBuilder<List<Post>>(
                          future: _postsFuture,
                          builder: (context, snap) {
                            Widget content;

                            if (snap.connectionState ==
                                ConnectionState.waiting) {
                              content = _buildSkeletonList(isMobile);
                            } else if (snap.hasError) {
                              content = _buildError(isMobile);
                            } else {
                              final posts = snap.data ?? <Post>[];
                              content = posts.isEmpty
                                  ? _buildEmpty(isMobile)
                                  : ListView.separated(
                                      key: const ValueKey('posts'),
                                      itemCount: posts.length,
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: isMobile ? 10 : 12),
                                      itemBuilder: (context, index) => PostCard(
                                        post: posts[index],
                                        index: index,
                                      ),
                                    );
                            }

                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: content,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                if (!compact)
                  SizedBox(
                    width: 320,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: const [
                          FadeSlideIn(index: 0, child: TrendingSkillsWidget()),
                          SizedBox(height: 12),
                          FadeSlideIn(
                            index: 1,
                            child: PeopleYouMayKnowWidget(),
                          ),
                          SizedBox(height: 12),
                          FadeSlideIn(index: 2, child: RecentActivityWidget()),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: compact && widget.showAppNavigation
              ? AppNavigation(
                  activeItem: AppNavItem.home,
                  useBottomNav: true,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                )
              : null,
        );
      },
    );
  }

  Widget _buildSkeletonList(bool isMobile) {
    return ListView.separated(
      key: const ValueKey('skeleton'),
      itemCount: 3,
      separatorBuilder: (_, __) => SizedBox(height: isMobile ? 10 : 12),
      itemBuilder: (_, __) => Container(
        padding: EdgeInsets.all(isMobile ? 12 : 14),
        decoration: BoxDecoration(
          color: const Color(0xFF16151F),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ShimmerBox(
                  height: isMobile ? 34 : 40,
                  width: isMobile ? 34 : 40,
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      ShimmerLine(height: 12, widthFactor: 0.35),
                      SizedBox(height: 6),
                      ShimmerLine(height: 10, widthFactor: 0.2),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 12 : 14),
            const ShimmerLine(height: 12, widthFactor: 0.9),
            const SizedBox(height: 6),
            const ShimmerLine(height: 12, widthFactor: 0.6),
            SizedBox(height: isMobile ? 12 : 14),
            ShimmerBox(height: isMobile ? 110 : 140),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(bool isMobile) {
    return Center(
      key: const ValueKey('empty'),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: isMobile ? 32 : 48,
        ),
        child: Text(
          'No posts yet',
          style: TextStyle(
            color: Colors.white54,
            fontSize: isMobile ? 13.5 : 14,
          ),
        ),
      ),
    );
  }

  Widget _buildError(bool isMobile) {
    return Center(
      key: const ValueKey('error'),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: isMobile ? 32 : 48,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Failed to load posts',
              style: TextStyle(
                color: Colors.white70,
                fontSize: isMobile ? 13.5 : 14,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isMobile ? 10 : 8),
            SizedBox(
              width: isMobile ? double.infinity : null,
              child: ElevatedButton(
                onPressed: () => setState(() => _postsFuture = _loadPosts()),
                child: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        if (ModalRoute.of(context)?.settings.name != '/home') {
          Navigator.of(context).pushReplacementNamed('/home');
        }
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

  Future<List<Post>> _loadPosts() async {
    try {
      final rawPosts = await ApiService.fetchPosts();
      return rawPosts
          .map((item) => Post.fromJson(item))
          .toList(growable: false);
    } catch (error) {
      throw Exception('Unable to load posts: $error');
    }
  }
}
