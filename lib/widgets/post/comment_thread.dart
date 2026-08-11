import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';

typedef CommentReplyCallback = void Function(Map<String, dynamic> comment);
typedef CommentLikeCallback = void Function(String commentId);

class CommentThread extends StatelessWidget {
  final List<Map<String, dynamic>> comments;
  final int depth;
  final CommentReplyCallback onReply;
  final CommentLikeCallback onLike;

  const CommentThread({
    super.key,
    required this.comments,
    this.depth = 0,
    required this.onReply,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'No comments yet. Be the first to reply.',
          style: const TextStyle(color: AppColors.textHint),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: comments.map((comment) {
        final replies = _normalizeComments(comment['replies']);
        return Padding(
          padding: EdgeInsets.only(left: depth * 14.0, bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CommentCard(
                comment: comment,
                onReply: onReply,
                onLike: onLike,
              ),
              if (replies.isNotEmpty)
                CommentThread(
                  comments: replies,
                  depth: depth + 1,
                  onReply: onReply,
                  onLike: onLike,
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  List<Map<String, dynamic>> _normalizeComments(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map<Map<String, dynamic>>(
            (item) => Map<String, dynamic>.from(item),
          )
          .toList();
    }
    return [];
  }
}

class _CommentCard extends StatelessWidget {
  final Map<String, dynamic> comment;
  final CommentReplyCallback onReply;
  final CommentLikeCallback onLike;

  const _CommentCard({
    required this.comment,
    required this.onReply,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    final author = comment['authorName']?.toString() ??
        comment['author']?['name']?.toString() ??
        'Unknown';
    final handle = comment['authorHandle']?.toString() ??
        comment['author']?['username']?.toString() ?? '';
    final avatarUrl = comment['authorAvatarUrl']?.toString();
    final text = comment['text']?.toString() ?? '';
    final time = comment['createdAt']?.toString();
    final likes = int.tryParse(comment['likes']?.toString() ?? '') ?? 0;
    final liked = comment['liked'] == true;
    final commentId = comment['id']?.toString() ?? '';
    final replyCount = _normalizeComments(comment['replies']).length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage:
                    avatarUrl != null && avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                backgroundColor: AppColors.surfacePrimary,
                child: avatarUrl == null || avatarUrl.isEmpty
                    ? Text(author.isNotEmpty ? author[0] : 'U', style: const TextStyle(color: AppColors.textPrimary))
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            author,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          _formatTimeAgo(time),
                          style: const TextStyle(color: AppColors.textHint, fontSize: 12),
                        ),
                      ],
                    ),
                    if (handle.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '@$handle',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: commentId.isEmpty ? null : () => onLike(commentId),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  child: Row(
                    children: [
                      Icon(
                        TablerIcons.heart,
                        size: 16,
                        color: liked ? AppColors.accentPrimary : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        likes.toString(),
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => onReply(comment),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Reply', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ),
              const Spacer(),
              if (replyCount > 0)
                Text(
                  '$replyCount replies',
                  style: const TextStyle(color: AppColors.textHint, fontSize: 12),
                ),
            ],
          ),
        ],
      ),
    );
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

  List<Map<String, dynamic>> _normalizeComments(dynamic value) {
    if (value is List) {
      return value
          .map<Map<String, dynamic>>(
            (item) => Map<String, dynamic>.from(item as Map),
          )
          .toList();
    }
    return [];
  }
}
