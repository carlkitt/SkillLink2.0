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

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 380;

        final buttons = <Widget>[
          _ActionButton(
            icon: TablerIcons.heart,
            label: 'Like',
            count: likeCount,
            active: liked,
            compact: compact,
            onTap: onLikeTap ?? () {},
          ),
          _ActionButton(
            icon: TablerIcons.message,
            label: 'Comment',
            count: commentCount,
            compact: compact,
            onTap: onCommentTap ?? () {},
          ),
          _ActionButton(
            icon: TablerIcons.share,
            label: 'Share',
            count: shareCount,
            compact: compact,
            onTap: onShareTap ?? () {},
          ),
          if (showPrimary)
            _ActionButton(
              icon: TablerIcons.send,
              label: primaryLabel,
              count: primaryCount,
              compact: compact,
              onTap: onPrimaryTap ?? () {},
            ),
        ];

        // Row + Expanded keeps every button on a single line and evenly
        // spaced, regardless of width — avoids the lopsided wrap you get
        // from Wrap(alignment: spaceBetween) with an odd number of items.
        return Row(
          children: [for (final button in buttons) Expanded(child: button)],
        );
      },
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
  final bool compact;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.count,
    this.active = false,
    this.compact = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.purple : Colors.white70;
    final iconSize = compact ? 16.0 : 20.0;
    final fontSize = compact ? 11.0 : 13.0;

    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 4 : 10,
          vertical: compact ? 6 : 10,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, color: color, size: iconSize),
      label: Text(
        count != null ? '$label · $count' : label,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        style: TextStyle(color: color, fontSize: fontSize),
      ),
    );
  }
}
