import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';
import '../../services/api_service.dart';
import '../../widgets/post/comment_composer.dart';
import '../../widgets/post/comment_thread.dart';

class PostDetailScreen extends StatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late Future<Map<String, dynamic>> _postFuture;
  Map<String, dynamic>? _replyTarget;

  @override
  void initState() {
    super.initState();
    _postFuture = ApiService.fetchPostById(widget.postId);
  }

  Future<void> _submitComment(String text) async {
    if (_replyTarget != null) {
      final replyId = _replyTarget!['id']?.toString() ?? '';
      if (replyId.isEmpty) {
        throw ArgumentError('Reply target id cannot be empty.');
      }
      await ApiService.replyComment(replyId, text);
    } else {
      if (widget.postId.isEmpty) {
        throw ArgumentError('Post id cannot be empty.');
      }
      await ApiService.createComment(widget.postId, text);
    }

    if (!mounted) return;
    setState(() {
      _replyTarget = null;
      _postFuture = ApiService.fetchPostById(widget.postId);
    });
  }

  Future<void> _handleLikeComment(String commentId) async {
    if (commentId.isEmpty) {
      throw ArgumentError('Comment id cannot be empty.');
    }
    await ApiService.likeComment(commentId);
    if (!mounted) return;
    setState(() {
      _postFuture = ApiService.fetchPostById(widget.postId);
    });
  }

  void _handleReply(Map<String, dynamic> comment) {
    setState(() {
      _replyTarget = comment;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.surfacePrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(TablerIcons.arrow_left),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Post'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _postFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Failed to load post', style: TextStyle(color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(() => _postFuture = ApiService.fetchPostById(widget.postId)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentPrimary),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final post = snapshot.data ?? {};
          final comments = _normalizeComments(post['comments']);
          final author = post['authorName']?.toString() ?? 'Unknown';
          final title = post['title']?.toString() ?? 'Post';
          final body = post['text']?.toString() ?? '';
          final skill = post['skill']?.toString() ?? 'Skill';
          final likes = int.tryParse(post['likes']?.toString() ?? '') ?? 0;
          final commentCount = comments.length;
          final shares = int.tryParse(post['shares']?.toString() ?? '') ?? 0;
          final images = post['images'] is List
              ? (post['images'] as List).whereType<String>().toList()
              : <String>[];
          final timestamp = post['createdAt']?.toString();
          final authorHandle = post['authorHandle']?.toString() ?? '';
          final verified = post['authorVerified'] == true;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 1000;
              return Padding(
                padding: const EdgeInsets.all(14),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildPostPanel(author, authorHandle, verified, timestamp, title, body, images, skill, likes, commentCount, shares),
                          ),
                          const SizedBox(width: 14),
                          SizedBox(width: 420, child: _buildCommentsPanel(comments)),
                        ],
                      )
                    : Column(
                        children: [
                          _buildPostPanel(author, authorHandle, verified, timestamp, title, body, images, skill, likes, commentCount, shares),
                          const SizedBox(height: 14),
                          Expanded(child: _buildCommentsPanel(comments)),
                        ],
                      ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPostPanel(
    String author,
    String authorHandle,
    bool verified,
    String? timestamp,
    String title,
    String body,
    List<String> images,
    String skill,
    int likes,
    int commentCount,
    int shares,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.purple,
                child: Text(author.isNotEmpty ? author[0] : 'U', style: const TextStyle(color: AppColors.textPrimary)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(author, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                        if (verified) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.accentPrimary, borderRadius: BorderRadius.circular(10)),
                            child: const Text('Verified', style: TextStyle(color: AppColors.textPrimary, fontSize: 11)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (authorHandle.isNotEmpty)
                          Text('@$authorHandle', style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                        if (authorHandle.isNotEmpty) const SizedBox(width: 8),
                        Text(_formatTimeAgo(timestamp), style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Text(body, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          if (images.isNotEmpty) ...[
            const SizedBox(height: 14),
            _buildImageGrid(images),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(12)),
            child: Text(skill, style: const TextStyle(color: AppColors.accentPrimary, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _PostActionButton(icon: TablerIcons.heart, label: 'Like', count: likes),
              _PostActionButton(icon: TablerIcons.message, label: 'Comment', count: commentCount),
              _PostActionButton(icon: TablerIcons.share, label: 'Share', count: shares),
              _PostActionButton(icon: TablerIcons.send, label: 'Hire'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsPanel(List<Map<String, dynamic>> comments) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Text(
              'Comments (${comments.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SingleChildScrollView(
                child: CommentThread(
                  comments: comments,
                  onReply: _handleReply,
                  onLike: _handleLikeComment,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: CommentComposer(
              onSubmit: _submitComment,
              mode: _replyTarget != null ? ComposerMode.reply : ComposerMode.newComment,
              placeholder: _replyTarget != null
                  ? 'Reply to @${_replyTarget!['authorHandle'] ?? 'user'}…'
                  : 'Write a comment…',
              onCancelReply: _replyTarget != null
                  ? () {
                      setState(() {
                        _replyTarget = null;
                      });
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(List<String> images) {
    if (images.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(images.first, fit: BoxFit.cover, height: 240, width: double.infinity),
      );
    }

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(images[0], fit: BoxFit.cover, height: 180),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              if (images.length > 1)
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(images[1], fit: BoxFit.cover, width: double.infinity),
                  ),
                ),
              const SizedBox(height: 8),
              if (images.length > 2)
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(images[2], fit: BoxFit.cover, width: double.infinity),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _normalizeComments(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map<Map<String, dynamic>>((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return [];
  }

  String _formatTimeAgo(String? isoString) {
    if (isoString == null) return 'now';
    final parsed = DateTime.tryParse(isoString);
    if (parsed == null) return 'now';

    final diff = DateTime.now().difference(parsed);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${parsed.month}/${parsed.day}/${parsed.year.toString().substring(2)}';
  }
}

class _PostActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;

  const _PostActionButton({
    required this.icon,
    required this.label,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextButton.icon(
        onPressed: () {},
        icon: Icon(icon, size: 18, color: AppColors.textSecondary),
        label: Text(
          count != null ? '$label · $count' : label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
