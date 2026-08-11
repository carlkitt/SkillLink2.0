import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../services/navigation_service.dart';

class _P {
  static const bg = Color(0xFF16151F);
  static const bgSoft = Color(0xFF1E1D2A);
  static const border = Color(0xFF2A2838);
  static const accent = Color(0xFF534AB7);
  static const accent2 = Color(0xFF6c4fd4);
  static const highlight = Color(0xFFb89eff);
  static const danger = Color(0xFFFF6B6B);
}

enum _PostAction { hire, apply, none }

_PostAction _resolveAction(Map<String, dynamic> post) {
  final raw = (post['type'] ?? post['postType'] ?? post['status'] ?? '')
      .toString()
      .toLowerCase();
  if (raw.contains('wanted')) return _PostAction.apply;
  if (raw.contains('skill')) return _PostAction.hire;
  return _PostAction.none;
}

/// Shows a glassmorphic popup with the full post info for a tapped map pin.
/// Does not display raw coordinates. Shows Hire / Apply depending on post
/// type, or just "View Post" for announcements/availability/shop posts.
Future<void> showPostInfoPopup(
  BuildContext context,
  Map<String, dynamic> post,
) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Post info',
    barrierColor: Colors.black.withOpacity(0.45),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, _, __) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return Opacity(
        opacity: curved.value,
        child: Transform.scale(
          scale: 0.92 + (0.08 * curved.value),
          child: Center(child: _PostPopupCard(post: post)),
        ),
      );
    },
  );
}

class _PostPopupCard extends StatelessWidget {
  final Map<String, dynamic> post;

  const _PostPopupCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final title =
        post['title'] as String? ??
        post['titleText'] as String? ??
        'Nearby service';
    final description =
        (post['description'] as String?) ??
        (post['body'] as String?) ??
        'No description available.';
    String skill;
    if (post['skill'] is String && (post['skill'] as String).isNotEmpty) {
      skill = post['skill'] as String;
    } else if (post['skills'] is List && (post['skills'] as List).isNotEmpty) {
      skill = (post['skills'] as List).first.toString();
    } else {
      skill = 'General';
    }
    final distance = post['distanceKm'] as num?;
    final price = post['price'] as num?;
    final author =
        (post['authorName'] as String?) ??
        (post['author']?['name']?.toString()) ??
        (post['authorUsername'] as String?) ??
        'Unknown';
    final authorId =
        (post['authorId'] ??
                post['author']?['id'] ??
                post['author']?['_id'] ??
                '')
            .toString();
    final postId = (post['id'] ?? post['_id'] ?? '').toString();
    final verified =
        post['verified'] == true || post['author']?['verified'] == true;
    final images =
        (post['images'] as List?)?.whereType<String>().toList() ??
        const <String>[];
    final action = _resolveAction(post);
    final statusRaw =
        (post['type'] ?? post['postType'] ?? post['status'] ?? 'SKILL')
            .toString()
            .toUpperCase();
    final statusColor = action == _PostAction.apply
        ? const Color(0xFFBB86FC)
        : _P.accent;

    final maxWidth = MediaQuery.of(context).size.width < 480
        ? MediaQuery.of(context).size.width * 0.9
        : 420.0;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: 560),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.07),
                    _P.bg.withOpacity(0.92),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
                boxShadow: [
                  BoxShadow(
                    color: _P.accent.withOpacity(0.25),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 12, 0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: authorId.isNotEmpty
                              ? () {
                                  Navigator.of(context).pop();
                                  PostNavigationService.openProfile(
                                    context,
                                    userId: authorId,
                                  );
                                }
                              : null,
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: _P.accent,
                            child: Text(
                              author.isNotEmpty ? author[0].toUpperCase() : '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      author,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ),
                                  if (verified) ...[
                                    const SizedBox(width: 4),
                                    const Icon(
                                      TablerIcons.user_check,
                                      color: _P.highlight,
                                      size: 15,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  statusRaw,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            TablerIcons.x,
                            color: Colors.white54,
                            size: 20,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            description,
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.45,
                              fontSize: 13.5,
                            ),
                          ),
                          if (images.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 96,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: images.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, i) => ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    images[i],
                                    width: 96,
                                    height: 96,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 96,
                                      height: 96,
                                      color: _P.bgSoft,
                                      child: const Icon(
                                        TablerIcons.photo_off,
                                        color: Colors.white24,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _InfoPill(icon: TablerIcons.tools, label: skill),
                              if (distance != null)
                                _InfoPill(
                                  icon: TablerIcons.map_pin,
                                  label:
                                      '${distance.toStringAsFixed(1)} km away',
                                ),
                              if (price != null)
                                _InfoPill(
                                  icon: TablerIcons.currency_peso,
                                  label: '₱${price.toStringAsFixed(0)}',
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: postId.isEmpty
                                ? null
                                : () {
                                    Navigator.of(context).pop();
                                    PostNavigationService.openPostDetail(
                                      context,
                                      postId: postId,
                                    );
                                  },
                            icon: const Icon(TablerIcons.eye, size: 16),
                            label: const Text('View Post'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white70,
                              side: const BorderSide(color: _P.border),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        if (action != _PostAction.none) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: postId.isEmpty
                                  ? null
                                  : () {
                                      Navigator.of(context).pop();
                                      // Routed into the same post-detail flow
                                      // your action bar's Hire / Apply button
                                      // already uses. Swap this for a direct
                                      // API call if you'd rather fire the
                                      // request straight from the map.
                                      PostNavigationService.openPostDetail(
                                        context,
                                        postId: postId,
                                      );
                                    },
                              icon: Icon(
                                action == _PostAction.hire
                                    ? TablerIcons.briefcase
                                    : TablerIcons.send,
                                size: 16,
                              ),
                              label: Text(
                                action == _PostAction.hire ? 'Hire' : 'Apply',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _P.accent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _P.bgSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _P.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _P.highlight),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
