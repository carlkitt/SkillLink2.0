import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../common/ui_effects.dart';

class ProfileHeader extends StatelessWidget {
  final Map<String, dynamic> user;
  final bool isOwnProfile;
  final bool isFollowing;
  final int unreadNotifications;
  final int pendingRequestsCount;
  final VoidCallback? onEditProfile;
  final VoidCallback? onMyRequests;
  final VoidCallback? onShareProfile;
  final VoidCallback? onLogout;
  final VoidCallback? onFollowToggle;
  final VoidCallback? onMessage;

  const ProfileHeader({
    required this.user,
    required this.isOwnProfile,
    required this.isFollowing,
    this.unreadNotifications = 0,
    this.pendingRequestsCount = 0,
    this.onEditProfile,
    this.onMyRequests,
    this.onShareProfile,
    this.onLogout,
    this.onFollowToggle,
    this.onMessage,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final displayName =
        user['name'] as String? ??
        user['displayName'] as String? ??
        'User Name';
    final handle =
        user['username'] as String? ?? user['handle'] as String? ?? 'username';
    final bio = user['bio'] as String? ?? 'No bio provided yet.';
    final location = user['location'] as String? ?? 'Not specified';
    final coverPhotoUrl = user['coverUrl'] as String? ?? '';
    final followers =
        (user['followers'] as List<dynamic>?)?.length ??
        (user['followersCount'] as int?) ??
        0;
    final following =
        (user['following'] as List<dynamic>?)?.length ??
        (user['followingCount'] as int?) ??
        0;
    final postsCount =
        (user['posts'] as List<dynamic>?)?.length ??
        (user['postsCount'] as int?) ??
        0;

    return FadeSlideIn(
      index: 0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final small = constraints.maxWidth < 380;
          final bannerHeight = small ? 140.0 : 190.0;
          final avatarRadius = small ? 32.0 : 42.0;
          final avatarInnerRadius = small ? 28.0 : 38.0;
          final avatarOverlap = avatarRadius * 2 * 0.55;

          return Card(
            color: const Color(0xFF16151F),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.0),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      height: bannerHeight,
                      width: double.infinity,
                      child: coverPhotoUrl.isNotEmpty
                          ? Image.network(
                              coverPhotoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF534AB7),
                                      Color(0xFF2B244F),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF534AB7),
                                    Color(0xFF2B244F),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                            ),
                    ),
                    if (isOwnProfile)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Row(
                          children: [
                            _IconBadgeButton(
                              icon: TablerIcons.bell,
                              badgeCount: unreadNotifications,
                              onTap: () {},
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                TablerIcons.settings,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Positioned(
                      left: 24,
                      bottom: -avatarOverlap,
                      child: Hero(
                        tag: 'profile-avatar-${user['id'] ?? handle}',
                        child: CircleAvatar(
                          radius: avatarRadius,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: avatarInnerRadius,
                            backgroundColor: const Color(0xFF1E1D2A),
                            backgroundImage:
                                user['avatarUrl'] is String &&
                                    (user['avatarUrl'] as String).isNotEmpty
                                ? NetworkImage(user['avatarUrl'] as String)
                                : null,
                            child:
                                user['avatarUrl'] is String &&
                                    (user['avatarUrl'] as String).isNotEmpty
                                ? null
                                : Text(
                                    displayName.isNotEmpty
                                        ? displayName[0].toUpperCase()
                                        : 'U',
                                    style: TextStyle(
                                      fontSize: small ? 22 : 28,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: avatarOverlap + 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: small ? 19 : 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '@$handle',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _StatPill(
                            label: 'Posts',
                            value: postsCount.toString(),
                          ),
                          _StatPill(
                            label: 'Followers',
                            value: followers.toString(),
                          ),
                          _StatPill(
                            label: 'Following',
                            value: following.toString(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      GlassCard(
                        padding: const EdgeInsets.all(14),
                        borderRadius: BorderRadius.circular(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bio,
                              style: const TextStyle(
                                color: Colors.white70,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  TablerIcons.map_pin,
                                  size: 16,
                                  color: Colors.white54,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    location,
                                    style: const TextStyle(
                                      color: Colors.white54,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _buildActionButtons(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildActionButtons(BuildContext context) {
    if (isOwnProfile) {
      return [
        _ProfileActionButton(label: 'Edit Profile', onTap: onEditProfile),
        _ProfileActionButton(
          label: 'My Requests',
          badgeCount: pendingRequestsCount,
          onTap: onMyRequests,
        ),
        _ProfileActionButton(label: 'Share Profile', onTap: onShareProfile),
        _ProfileActionButton(
          label: 'Logout',
          onTap: onLogout,
          backgroundColor: Colors.redAccent,
        ),
        _ProfileActionButton(icon: TablerIcons.dots, label: '', onTap: () {}),
      ];
    }

    return [
      _ProfileActionButton(
        label: isFollowing ? 'Following' : 'Follow',
        onTap: onFollowToggle,
        backgroundColor: isFollowing ? Colors.white24 : Colors.purple,
      ),
      _ProfileActionButton(label: 'Message', onTap: onMessage),
      _ProfileActionButton(label: 'Share Profile', onTap: onShareProfile),
      _ProfileActionButton(icon: TablerIcons.dots, label: '', onTap: () {}),
    ];
  }
}

class _IconBadgeButton extends StatelessWidget {
  final IconData icon;
  final int badgeCount;
  final VoidCallback onTap;

  const _IconBadgeButton({
    required this.icon,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: Colors.white),
        ),
        Positioned(
          right: 2,
          top: 6,
          child: AnimatedScale(
            scale: badgeCount > 0 ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.elasticOut,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badgeCount.toString(),
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1D2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final int badgeCount;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const _ProfileActionButton({
    this.icon,
    required this.label,
    this.badgeCount = 0,
    this.backgroundColor,
    this.onTap,
  });

  @override
  State<_ProfileActionButton> createState() => _ProfileActionButtonState();
}

class _ProfileActionButtonState extends State<_ProfileActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final hasLabel = widget.label.isNotEmpty;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? const Color(0xFF2A2838),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 16, color: Colors.white),
                  if (hasLabel) const SizedBox(width: 8),
                ],
                if (hasLabel)
                  Text(
                    widget.label,
                    style: const TextStyle(color: Colors.white),
                  ),
                if (widget.badgeCount > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.badgeCount.toString(),
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
