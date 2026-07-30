import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabler_icons/tabler_icons.dart';

/// Improved post card matching the Home feed spec: header, type pill,
/// responsive image area (placeholder), engagement summary, inline
/// recent comment preview and action bar.
class PostCard extends StatefulWidget {
  final Map<String, dynamic>? post;
  const PostCard({Key? key, this.post}) : super(key: key);

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool liked = false;
  bool _likeStateLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadLikeState();
  }

  @override
  void didUpdateWidget(covariant PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post?['id'] != widget.post?['id']) {
      _likeStateLoaded = false;
      liked = false;
      _loadLikeState();
    }
  }

  Future<void> _loadLikeState() async {
    final prefs = await SharedPreferences.getInstance();
    final id = widget.post?['id']?.toString() ?? '';
    if (id.isNotEmpty) {
      final saved = prefs.getBool('post_liked_$id');
      if (mounted) {
        setState(() {
          liked = saved ?? false;
          _likeStateLoaded = true;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          liked = false;
          _likeStateLoaded = true;
        });
      }
    }
  }

  Future<void> _saveLikeState(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final id = widget.post?['id']?.toString() ?? '';
    if (id.isNotEmpty) {
      await prefs.setBool('post_liked_$id', value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post ?? {};
    final author = post['authorName'] as String? ?? 'User Name';
    final text = post['text'] as String? ?? 'Post body text goes here.';
    final skill = post['skill'] as String? ?? 'Skill';
    final likes = (post['likes'] as int?) ?? 0;
    final comments = (post['comments'] as int?) ?? 0;
    final shares = (post['shares'] as int?) ?? 0;
    final recentComments = ((post['recentComments'] as List<dynamic>?)?.cast<Map<String, dynamic>>()) ?? [];
    final imageList = (post['images'] as List<dynamic>?)?.cast<dynamic>() ?? [];
    final displayedLikes = likes + (liked ? 1 : 0);

    return Card(
      color: const Color(0xFF16151F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: avatar, name, verified, type pill, timestamp, overflow
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(backgroundColor: Colors.purple, child: Text(author.isNotEmpty ? author[0] : 'U')),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(author, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(width: 6),
                          // verified badge (placeholder)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.blueGrey, borderRadius: BorderRadius.circular(12)),
                            child: const Text('✓', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(children: [Text('2h', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)), const SizedBox(width: 8),
                        Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(border: Border.all(color: Colors.purple), borderRadius: BorderRadius.circular(12)), child: Text('SKILL', style: TextStyle(color: Colors.purple, fontSize: 12))),
                      ]),
                    ],
                  ),
                ),
                IconButton(onPressed: () {}, icon: const Icon(TablerIcons.dots, color: Colors.white70))
              ],
            ),
            const SizedBox(height: 12),
            // Body text
            Text(text, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 10),

            // Responsive image placeholder grid (if images exist; using placeholder box now)
            if (imageList.isNotEmpty)
              _buildImageGrid(imageList)
            else
              const SizedBox.shrink(),

            const SizedBox(height: 8),
            // skill pill
            Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:4), decoration: BoxDecoration(border: Border.all(color: Colors.purple), borderRadius: BorderRadius.circular(12)), child: Text(skill, style: const TextStyle(color: Colors.purple))),
            const SizedBox(height: 8),

            // engagement summary
            Text('$displayedLikes people liked this · $comments comments · $shares shares', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54)),
            const SizedBox(height: 8),

            // Inline recent comments (show up to 1)
            if (recentComments.isNotEmpty) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 14, child: Text((recentComments[0]['author'] as String?)?.substring(0,1) ?? 'U')),
                title: Text(recentComments[0]['author'] ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                subtitle: Text(recentComments[0]['text'] ?? '', style: const TextStyle(color: Colors.white70)),
              ),
              if (comments > 1)
                GestureDetector(onTap: () {}, child: Text('View all $comments comments', style: const TextStyle(color: Colors.blueAccent)))
            ] else ...[
              const Text('Be the first to comment...', style: TextStyle(color: Colors.white54))
            ],

            const Divider(color: Colors.white12),

            // Action bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ActionButton(icon: TablerIcons.heart, label: 'Like', active: liked, onTap: () async {
                    final newValue = !liked;
                    setState(() {
                      liked = newValue;
                    });
                    await _saveLikeState(newValue);
                  }),
                _ActionButton(icon: TablerIcons.message, label: 'Comment', onTap: () {}),
                _ActionButton(icon: TablerIcons.share, label: 'Share', onTap: () {}),
                _ActionButton(icon: TablerIcons.send, label: 'Hire', onTap: () {}),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid(List images) {
    // Simple responsive placeholder grid — replace with real images when available
    if (images.length == 1) {
      return Container(height: 220, color: Colors.black26, child: const Center(child: Icon(TablerIcons.photo, size: 48)));
    }
    // two-up grid
    return Row(children: [
      Expanded(child: Container(height: 160, margin: const EdgeInsets.only(right:4), color: Colors.black26, child: const Center(child: Icon(TablerIcons.photo)))),
      Expanded(child: Container(height: 160, margin: const EdgeInsets.only(left:4), color: Colors.black26, child: const Center(child: Icon(TablerIcons.photo)))),
    ]);
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, this.active = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.purple : Colors.white70;
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: color),
      label: Text(label, style: TextStyle(color: color)),
    );
  }
}
