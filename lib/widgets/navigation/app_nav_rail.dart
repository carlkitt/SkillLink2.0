import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants.dart';
import '../../providers/auth_provider.dart';

enum AppNavItem { home, nearby, post, messages, profile }

class AppNavRail extends StatefulWidget {
  final AppNavItem activeItem;
  final ValueChanged<AppNavItem>? onItemSelected;
  final bool compact;
  final VoidCallback? onViewProfile;

  const AppNavRail({
    super.key,
    required this.activeItem,
    this.onItemSelected,
    this.compact = false,
    this.onViewProfile,
  });

  @override
  State<AppNavRail> createState() => _AppNavRailState();
}

class _AppNavRailState extends State<AppNavRail>
    with SingleTickerProviderStateMixin {
  bool _hoveringProfile = false;
  late final AnimationController _logoController;

  // The Profile screen is reachable from the avatar row below, so it's
  // intentionally left out of the destinations list to avoid showing two
  // separate "go to profile" controls.
  static const List<AppNavItem> _destinationItems = [
    AppNavItem.home,
    AppNavItem.nearby,
    AppNavItem.post,
    AppNavItem.messages,
  ];

  static const List<IconData> _icons = [
    TablerIcons.home,
    TablerIcons.map_pin,
    TablerIcons.circle_plus,
    TablerIcons.message_circle,
  ];

  static const List<String> _labels = ['Home', 'Nearby', 'Post', 'Messages'];

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompact =
        widget.compact || MediaQuery.of(context).size.width < 1000;
    final profileName =
        AuthProvider.profile?['name']?.toString() ?? 'Your profile';

    return SizedBox(
      height: double.infinity,
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            width: isCompact ? 84 : 232,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.surfacePrimary.withValues(alpha: 0.62),
                  AppColors.surfacePrimary.withValues(alpha: 0.40),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              border: Border(
                right: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildLogo(isCompact),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      for (int i = 0; i < _destinationItems.length; i++)
                        _GlassNavTile(
                          icon: _icons[i],
                          label: _labels[i],
                          selected: widget.activeItem == _destinationItems[i],
                          compact: isCompact,
                          onTap: () =>
                              widget.onItemSelected?.call(_destinationItems[i]),
                        ),
                    ],
                  ),
                ),
                _buildProfileFooter(isCompact, profileName),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(bool isCompact) {
    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, child) {
        final glow = 0.25 + (_logoController.value * 0.25);
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: isCompact ? 0 : 20),
          child: Row(
            mainAxisAlignment: isCompact
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentPrimary.withValues(alpha: glow),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SvgPicture.asset(
                    'assets/images/skilllink_logo.svg',
                    fit: BoxFit.cover,
                    width: 42,
                    height: 42,
                  ),
                ),
              ),
              if (!isCompact) ...[
                const SizedBox(width: 12),
                const Text(
                  'SkillHive',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileFooter(bool isCompact, String profileName) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ValueListenableBuilder<Map<String, dynamic>?>(
        valueListenable: AuthProvider.profileNotifier,
        builder: (_, profile, __) {
          final avatarUrl = profile?['avatarUrl']?.toString();

          final avatar = Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.accentPrimary, Color(0xFF8B7FE8)],
              ),
            ),
            child: CircleAvatar(
              radius: isCompact ? 16 : 18,
              backgroundColor: AppColors.surfacePrimary,
              backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                  ? NetworkImage(avatarUrl)
                  : null,
              child: avatarUrl == null || avatarUrl.isEmpty
                  ? const Icon(
                      TablerIcons.user,
                      color: Colors.white70,
                      size: 16,
                    )
                  : null,
            ),
          );

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hoveringProfile = true),
            onExit: (_) => setState(() => _hoveringProfile = false),
            child: GestureDetector(
              onTap: widget.onViewProfile,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _hoveringProfile
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: isCompact
                    ? Center(child: avatar)
                    : Row(
                        children: [
                          avatar,
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profileName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'View profile',
                                  style: TextStyle(
                                    color: AppColors.accentPrimary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            TablerIcons.chevron_right,
                            color: Colors.white38,
                            size: 16,
                          ),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GlassNavTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback? onTap;

  const _GlassNavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  State<_GlassNavTile> createState() => _GlassNavTileState();
}

class _GlassNavTileState extends State<_GlassNavTile> {
  bool _hovering = false;
  double _pressScale = 1;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    final tile = AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 0 : 14,
        vertical: 12,
      ),
      alignment: widget.compact ? Alignment.center : Alignment.centerLeft,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: selected
            ? const LinearGradient(
                colors: [AppColors.accentPrimary, Color(0xFF6C4FD4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: selected
            ? null
            : (_hovering
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.transparent),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.accentPrimary.withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: widget.compact ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: widget.compact
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          AnimatedScale(
            scale: selected ? 1.08 : (_hovering ? 1.04 : 1.0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: Icon(
              widget.icon,
              size: 22,
              color: selected ? Colors.white : Colors.white70,
            ),
          ),
          if (!widget.compact) ...[
            const SizedBox(width: 14),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                color: selected ? Colors.white : Colors.white70,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
              child: Text(widget.label),
            ),
          ],
        ],
      ),
    );

    final content = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressScale = 0.96),
        onTapCancel: () => setState(() => _pressScale = 1),
        onTapUp: (_) => setState(() => _pressScale = 1),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressScale,
          duration: const Duration(milliseconds: 120),
          child: tile,
        ),
      ),
    );

    if (widget.compact) {
      return Tooltip(message: widget.label, child: content);
    }
    return content;
  }
}

class AppNavigation extends StatelessWidget {
  final AppNavItem activeItem;
  final ValueChanged<AppNavItem>? onItemSelected;
  final bool compact;
  final bool useBottomNav;
  final VoidCallback? onViewProfile;

  const AppNavigation({
    super.key,
    required this.activeItem,
    this.onItemSelected,
    this.onViewProfile,
    this.compact = false,
    this.useBottomNav = false,
  });

  static int _bottomIndexOf(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        return 0;
      case AppNavItem.nearby:
        return 1;
      case AppNavItem.post:
        return 2;
      case AppNavItem.messages:
        return 3;
      case AppNavItem.profile:
        return 4;
    }
  }

  static AppNavItem _itemForBottomIndex(int index) {
    switch (index) {
      case 0:
        return AppNavItem.home;
      case 1:
        return AppNavItem.nearby;
      case 2:
        return AppNavItem.post;
      case 3:
        return AppNavItem.messages;
      default:
        return AppNavItem.profile;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (useBottomNav) {
      return ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.surfacePrimary.withValues(alpha: 0.72),
                  AppColors.surfacePrimary.withValues(alpha: 0.55),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
              ),
            ),
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              currentIndex: _bottomIndexOf(activeItem),
              selectedItemColor: AppColors.accentPrimary,
              unselectedItemColor: Colors.white70,
              showUnselectedLabels: true,
              onTap: (index) {
                final item = _itemForBottomIndex(index);
                if (item == AppNavItem.profile) {
                  onViewProfile?.call();
                  return;
                }
                onItemSelected?.call(item);
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(TablerIcons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(TablerIcons.map_pin),
                  label: 'Nearby',
                ),
                BottomNavigationBarItem(
                  icon: Icon(TablerIcons.circle_plus),
                  label: 'Post',
                ),
                BottomNavigationBarItem(
                  icon: Icon(TablerIcons.message_circle),
                  label: 'Messages',
                ),
                BottomNavigationBarItem(
                  icon: Icon(TablerIcons.user),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppNavRail(
      activeItem: activeItem,
      compact: compact,
      onItemSelected: onItemSelected,
      onViewProfile: onViewProfile,
    );
  }
}
