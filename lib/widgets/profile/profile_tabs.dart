import 'package:flutter/material.dart';
import '../../models/post.dart';
import '../common/ui_effects.dart';
import '../feed/post_card.dart';

class ProfileTabs extends StatefulWidget {
  final List<Map<String, dynamic>> posts;
  final Map<String, dynamic> user;

  const ProfileTabs({required this.posts, required this.user, super.key});

  @override
  State<ProfileTabs> createState() => _ProfileTabsState();
}

class _ProfileTabsState extends State<ProfileTabs> {
  int _selectedIndex = 0;

  static const _tabLabels = ['All', 'About', 'Posts', 'Photos', 'Skills'];

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
    // Reset the profile's primary vertical scroll if it is attached to a real
    // scroll view. Shorter tabs can otherwise keep a stale offset and leave an
    // empty band at the top.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final primaryScrollController = PrimaryScrollController.maybeOf(context);
      if (primaryScrollController == null ||
          primaryScrollController.positions.isEmpty) {
        return;
      }

      final position = primaryScrollController.position;
      if (position.hasContentDimensions) {
        position.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ToggleButtons(
              isSelected: List.generate(
                _tabLabels.length,
                (index) => index == _selectedIndex,
              ),
              onPressed: _onTabSelected,
              borderRadius: BorderRadius.circular(12),
              selectedColor: Colors.white,
              color: Colors.white70,
              fillColor: const Color(0xFF534AB7),
              renderBorder: false,
              constraints: const BoxConstraints(minHeight: 40, minWidth: 76),
              children: _tabLabels
                  .map(
                    (label) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(label),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: SizedBox(
            key: ValueKey(_selectedIndex),
            width: double.infinity,
            child: _buildTabContent(context),
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent(BuildContext context) {
    switch (_selectedIndex) {
      case 0:
        return _buildAllTab(context);
      case 1:
        return _buildAboutTab(context);
      case 2:
        return _buildPostsTab(context);
      case 3:
        return _buildPhotosTab(context);
      default:
        return _buildSkillsTab(context);
    }
  }

  Widget _buildAllTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAboutTab(context),
        const SizedBox(height: 18),
        _buildPostsTab(context),
        const SizedBox(height: 18),
        _buildPhotosTab(context),
        const SizedBox(height: 18),
        _buildSkillsTab(context),
      ],
    );
  }

  Widget _buildAboutTab(BuildContext context) {
    final bio = widget.user['bio'] as String? ?? 'No bio available.';
    final location = widget.user['location'] as String? ?? 'Not specified';
    final education =
        widget.user['education'] as String? ?? 'No education information';
    final skills =
        (widget.user['skills'] as List<dynamic>?)?.cast<String>() ?? [];

    return GlassCard(
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'Bio'),
          const SizedBox(height: 8),
          Text(
            bio,
            style: const TextStyle(color: Colors.white70, height: 1.35),
          ),
          const SizedBox(height: 14),
          _InfoRow(label: 'Location', value: location),
          const SizedBox(height: 10),
          _InfoRow(label: 'Education', value: education),
          const SizedBox(height: 10),
          _InfoRow(
            label: 'Skills',
            value: skills.isNotEmpty ? skills.join(', ') : 'No skills listed',
          ),
        ],
      ),
    );
  }

  Widget _buildPostsTab(BuildContext context) {
    final posts = widget.posts;
    if (posts.isEmpty) {
      return const Center(
        child: Text('No posts yet', style: TextStyle(color: Colors.white70)),
      );
    }

    return Column(
      children: List.generate(posts.length, (i) {
        final parsedPost = Post.fromJson(posts[i]);
        final isPinned = parsedPost.isPinned;
        return FadeSlideIn(
          index: i,
          baseDelay: const Duration(milliseconds: 40),
          child: Column(
            children: [
              if (isPinned)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2838),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple),
                  ),
                  child: const Text(
                    'Pinned post',
                    style: TextStyle(
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              PostCard(post: parsedPost),
              const SizedBox(height: 12),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPhotosTab(BuildContext context) {
    final photos = widget.posts
        .expand((post) => Post.fromJson(post).images)
        .toList();

    if (photos.isEmpty) {
      return const Center(
        child: Text('No photos added', style: TextStyle(color: Colors.white70)),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Fit as many tiles as the available width allows, so photos never
        // overflow a narrow phone screen.
        final tileSize = constraints.maxWidth < 360 ? 92.0 : 104.0;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(photos.length, (i) {
            return FadeSlideIn(
              index: i,
              baseDelay: const Duration(milliseconds: 30),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: tileSize,
                  height: tileSize,
                  color: const Color(0xFF1E1D2A),
                  child: Image.network(
                    photos[i],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.photo, color: Colors.white24),
                    ),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const ShimmerBox(
                        height: double.infinity,
                        width: double.infinity,
                      );
                    },
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSkillsTab(BuildContext context) {
    final skills =
        (widget.user['skills'] as List<dynamic>?)?.cast<String>() ?? [];
    if (skills.isEmpty) {
      return const Center(
        child: Text('No skills added', style: TextStyle(color: Colors.white70)),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(skills.length, (i) {
        return FadeSlideIn(
          index: i,
          baseDelay: const Duration(milliseconds: 30),
          child: Chip(
            label: Text(skills[i], style: const TextStyle(color: Colors.white)),
            backgroundColor: const Color(0xFF2A2838),
          ),
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            '$label:',
            style: const TextStyle(
              color: Colors.white54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }
}
