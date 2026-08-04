import 'package:flutter/material.dart';
import '../../models/post.dart';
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

  @override
  Widget build(BuildContext context) {
    final tabLabels = ['All', 'About', 'Posts', 'Photos', 'Skills'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ToggleButtons(
          isSelected: List.generate(
            tabLabels.length,
            (index) => index == _selectedIndex,
          ),
          onPressed: (index) => setState(() => _selectedIndex = index),
          borderRadius: BorderRadius.circular(12),
          selectedColor: Colors.white,
          color: Colors.white70,
          fillColor: const Color(0xFF534AB7),
          constraints: const BoxConstraints(minHeight: 42, minWidth: 84),
          children: tabLabels.map((label) => Text(label)).toList(),
        ),
        const SizedBox(height: 16),
        if (_selectedIndex == 0)
          _buildAllTab(context)
        else if (_selectedIndex == 1)
          _buildAboutTab(context)
        else if (_selectedIndex == 2)
          _buildPostsTab(context)
        else if (_selectedIndex == 3)
          _buildPhotosTab(context)
        else
          _buildSkillsTab(context),
      ],
    );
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Bio'),
        Text(bio, style: const TextStyle(color: Colors.white70)),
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
      children: posts.map((post) {
        final parsedPost = Post.fromJson(post);
        final isPinned = parsedPost.isPinned;
        return Column(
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
        );
      }).toList(),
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

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: photos.map((photo) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 104,
            height: 104,
            color: const Color(0xFF1E1D2A),
            child: Image.network(
              photo,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Icon(Icons.photo, color: Colors.white24)),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
            ),
          ),
        );
      }).toList(),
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
      children: skills
          .map(
            (skill) => Chip(
              label: Text(skill, style: const TextStyle(color: Colors.white)),
              backgroundColor: const Color(0xFF2A2838),
            ),
          )
          .toList(),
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
