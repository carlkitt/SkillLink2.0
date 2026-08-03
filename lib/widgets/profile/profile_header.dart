import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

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
    final displayName = user['displayName'] as String? ?? 'User Name';
    final handle = user['handle'] as String? ?? 'username';
    final bio = user['bio'] as String? ?? 'No bio provided yet.';
    final location = user['location'] as String? ?? 'Not specified';
    final followers = user['followersCount'] as int? ?? 0;
    final following = user['followingCount'] as int? ?? 0;
    final postsCount = user['postsCount'] as int? ?? 0;

    return Card(
      color: const Color(0xFF16151F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 190,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF534AB7), Color(0xFF2B244F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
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
                          icon: const Icon(TablerIcons.settings, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  left: 24,
                  bottom: -40,
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: const Color(0xFF1E1D2A),
                      child: Text(
                        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 28, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(displayName, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('@$handle', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatPill(label: 'Posts', value: postsCount.toString()),
                      const SizedBox(width: 8),
                      _StatPill(label: 'Followers', value: followers.toString()),
                      const SizedBox(width: 8),
                      _StatPill(label: 'Following', value: following.toString()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(bio, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(TablerIcons.map_pin, size: 16, color: Colors.white54),
                      const SizedBox(width: 6),
                      Text(location, style: const TextStyle(color: Colors.white54)),
                    ],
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
        _ProfileActionButton(label: 'Logout', onTap: onLogout, backgroundColor: Colors.redAccent),
        _ProfileActionButton(icon: TablerIcons.dots, label: '', onTap: () {}),
      ];
    }

    return [
      _ProfileActionButton(label: isFollowing ? 'Following' : 'Follow', onTap: onFollowToggle, backgroundColor: isFollowing ? Colors.white24 : Colors.purple),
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

  const _IconBadgeButton({required this.icon, required this.badgeCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(onPressed: onTap, icon: Icon(icon, color: Colors.white)),
        if (badgeCount > 0)
          Positioned(
            right: 2,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12)),
              child: Text(badgeCount.toString(), style: const TextStyle(fontSize: 10, color: Colors.white)),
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
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }
}

class _ProfileActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final int badgeCount;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const _ProfileActionButton({this.icon, required this.label, this.badgeCount = 0, this.backgroundColor, this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasLabel = label.isNotEmpty;
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? const Color(0xFF2A2838),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      onPressed: onTap,
      icon: icon != null ? Icon(icon, size: 16) : const SizedBox.shrink(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasLabel) Text(label),
          if (badgeCount > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
              child: Text(badgeCount.toString(), style: const TextStyle(fontSize: 12, color: Colors.white)),
            ),
          ]
        ],
      ),
    );
  }
}
