import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../models/post.dart';

class PostActionBar extends StatelessWidget {
  final Post? post;
  final bool liked;
  final int? likeCount;
  final int? commentCount;
  final int? shareCount;
  final int? primaryCount;
  final VoidCallback? onLikeTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onPrimaryTap;

  const PostActionBar({
    super.key,
    this.post,
    this.liked = false,
    this.likeCount,
    this.commentCount,
    this.shareCount,
    this.primaryCount,
    this.onLikeTap,
    this.onCommentTap,
    this.onShareTap,
    this.onPrimaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryLabel = _primaryActionLabel(post?.type);
    final showPrimary = primaryLabel != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: TablerIcons.heart,
          label: 'Like',
          count: likeCount,
          active: liked,
          onTap: onLikeTap ?? () {},
        ),
        _ActionButton(
          icon: TablerIcons.message,
          label: 'Comment',
          count: commentCount,
          onTap: onCommentTap ?? () {},
        ),
        _ActionButton(
          icon: TablerIcons.share,
          label: 'Share',
          count: shareCount,
          onTap: onShareTap ?? () {},
        ),
        if (showPrimary)
          _ActionButton(
            icon: TablerIcons.send,
            label: primaryLabel,
            count: primaryCount,
            onTap: onPrimaryTap ?? () {},
          ),
      ],
    );
  }

  static String? _primaryActionLabel(String? type) {
    switch (type?.toLowerCase()) {
      case 'skill_showcase':
      case 'skillshowcase':
        return 'Hire';
      case 'wanted':
        return 'Apply';
      case 'announcement':
      case 'availability':
      case 'shop':
      case 'shared':
      case 'share':
      case 'wrapped':
      case 'wrapper':
      case '':
      case null:
        return null;
      default:
        return null;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;
  final bool active;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.count,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.purple : Colors.white70;
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: color),
      label: Text(
        count != null ? '$label · $count' : label,
        style: TextStyle(color: color),
      ),
    );
  }
}
