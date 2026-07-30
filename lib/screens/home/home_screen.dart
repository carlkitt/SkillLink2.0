import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';
import '../../services/api_service.dart';
import '../../widgets/feed/post_card.dart';
import '../../widgets/home/trending_skills_widget.dart';
import '../../widgets/home/people_you_may_know_widget.dart';
import '../../widgets/home/recent_activity_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Map<String, dynamic>>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = ApiService.fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 1000;
        return Scaffold(
          backgroundColor: const Color(0xFF0D0C14),
          body: SafeArea(
            child: Row(
              children: [
                // Left nav
                if (isWide)
                  NavigationRail(
                    selectedIndex: 0,
                    destinations: const [
                      NavigationRailDestination(
                          icon: Icon(TablerIcons.home), label: Text('Home')),
                      NavigationRailDestination(
                          icon: Icon(TablerIcons.map_pin), label: Text('Nearby')),
                      NavigationRailDestination(
                          icon: Icon(TablerIcons.plus), label: Text('Post')),
                      NavigationRailDestination(
                          icon: Icon(TablerIcons.message), label: Text('Messages')),
                      NavigationRailDestination(
                          icon: Icon(TablerIcons.user), label: Text('Profile')),
                    ],
                  ),

                // Center feed
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _postsFuture,
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return ListView.separated(
                            itemCount: 3,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (_, __) => const SizedBox(
                                height: 160,
                                child: Card(child: Center(child: CircularProgressIndicator()))),
                          );
                        }

                        if (snap.hasError) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Failed to load posts'),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                    onPressed: () => setState(() => _postsFuture = ApiService.fetchPosts()),
                                    child: const Text('Retry'))
                              ],
                            ),
                          );
                        }

                        final posts = snap.data ?? [];
                        if (posts.isEmpty) {
                          return Center(child: Text('No posts yet'));
                        }

                        return ListView.separated(
                          itemCount: posts.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) => PostCard(post: posts[index]),
                        );
                      },
                    ),
                  ),
                ),

                // Right column widgets
                if (isWide)
                  SizedBox(
                    width: 320,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: const [
                          TrendingSkillsWidget(),
                          SizedBox(height: 12),
                          PeopleYouMayKnowWidget(),
                          SizedBox(height: 12),
                          RecentActivityWidget(),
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
}
