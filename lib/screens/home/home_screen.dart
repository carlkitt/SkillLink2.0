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

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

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
        final compact = constraints.maxWidth < 1000;
        return Scaffold(
          backgroundColor: const Color(0xFF0D0C14),
          body: SafeArea(
            child: Row(
              children: [
                AppNavRail(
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
                        padding: const EdgeInsets.all(12.0),
                        child: FutureBuilder<List<Post>>(
                          future: _postsFuture,
                          builder: (context, snap) {
                            Widget content;

                            if (snap.connectionState ==
                                ConnectionState.waiting) {
                              content = _buildSkeletonList();
                            } else if (snap.hasError) {
                              content = _buildError();
                            } else {
                              final posts = snap.data ?? <Post>[];
                              content = posts.isEmpty
                                  ? const Center(
                                      key: ValueKey('empty'),
                                      child: Text(
                                        'No posts yet',
                                        style: TextStyle(color: Colors.white54),
                                      ),
                                    )
                                  : ListView.separated(
                                      key: const ValueKey('posts'),
                                      itemCount: posts.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: 12),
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
        );
      },
    );
  }

  Widget _buildSkeletonList() {
    return ListView.separated(
      key: const ValueKey('skeleton'),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16151F),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                ShimmerBox(
                  height: 40,
                  width: 40,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerLine(height: 12, widthFactor: 0.35),
                      SizedBox(height: 6),
                      ShimmerLine(height: 10, widthFactor: 0.2),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const ShimmerLine(height: 12, widthFactor: 0.9),
            const SizedBox(height: 6),
            const ShimmerLine(height: 12, widthFactor: 0.6),
            const SizedBox(height: 14),
            const ShimmerBox(height: 140),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      key: const ValueKey('error'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Failed to load posts',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => setState(() => _postsFuture = _loadPosts()),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        if (ModalRoute.of(context)?.settings.name != '/home') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        }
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
        final userId = AuthProvider.userId ?? '';
        if (userId.isEmpty) {
          return;
        }
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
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
