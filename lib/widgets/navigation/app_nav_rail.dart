import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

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

class _AppNavRailState extends State<AppNavRail> {
  bool _hoveringProfile = false;

  // The Profile screen is reachable from the avatar row below, so it's
  // intentionally left out of the destinations list to avoid showing two
  // separate "go to profile" controls.
  static const List<AppNavItem> _destinationItems = [
    AppNavItem.home,
    AppNavItem.nearby,
    AppNavItem.post,
    AppNavItem.messages,
  ];

  @override
  Widget build(BuildContext context) {
    final isCompact =
        widget.compact || MediaQuery.of(context).size.width < 1000;
    final profileName =
        AuthProvider.profile?['name']?.toString() ?? 'Your profile';
    final avatarUrl = AuthProvider.profile?['avatarUrl']?.toString();

    return Container(
      width: isCompact ? 76 : 220,
      color: AppColors.surfacePrimary,
      child: NavigationRail(
        backgroundColor: AppColors.surfacePrimary,
        selectedIndex: _indexOf(widget.activeItem),
        onDestinationSelected: (index) {
          if (index >= 0 && index < _destinationItems.length) {
            widget.onItemSelected?.call(_destinationItems[index]);
          }
        },
        extended: !isCompact,
        labelType: isCompact ? NavigationRailLabelType.none : null,
        minExtendedWidth: 220,
        useIndicator: true,
        indicatorColor: AppColors.accentPrimary.withValues(alpha: 0.16),
        selectedIconTheme: const IconThemeData(color: AppColors.accentPrimary),
        unselectedIconTheme: const IconThemeData(color: Colors.white70),
        selectedLabelTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
        leading: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accentPrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(TablerIcons.sparkles, color: Colors.white),
              ),
              if (!isCompact) ...[
                const SizedBox(height: 12),
                const Text(
                  'SkillLink',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ],
          ),
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Icon(TablerIcons.home),
            selectedIcon: Icon(TablerIcons.home),
            label: Text('Home'),
          ),
          NavigationRailDestination(
            icon: Icon(TablerIcons.map_pin),
            selectedIcon: Icon(TablerIcons.map_pin),
            label: Text('Nearby'),
          ),
          NavigationRailDestination(
            icon: Icon(TablerIcons.plus),
            selectedIcon: Icon(TablerIcons.plus),
            label: Text('Post'),
          ),
          NavigationRailDestination(
            icon: Icon(TablerIcons.message),
            selectedIcon: Icon(TablerIcons.message),
            label: Text('Messages'),
          ),
        ],
        trailing: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 12),
              if (isCompact)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => setState(() => _hoveringProfile = true),
                  onExit: (_) => setState(() => _hoveringProfile = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: _hoveringProfile
                          ? AppColors.accentPrimary.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: widget.onViewProfile,
                      icon: CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.accentPrimary,
                        backgroundImage:
                            avatarUrl != null && avatarUrl.isNotEmpty
                            ? NetworkImage(avatarUrl)
                            : null,
                        child: avatarUrl == null || avatarUrl.isEmpty
                            ? const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    ),
                  ),
                )
              else
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => setState(() => _hoveringProfile = true),
                  onExit: (_) => setState(() => _hoveringProfile = false),
                  child: GestureDetector(
                    onTap: widget.onViewProfile,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _hoveringProfile
                            ? AppColors.accentPrimary.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.accentPrimary,
                            backgroundImage:
                                avatarUrl != null && avatarUrl.isNotEmpty
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl == null || avatarUrl.isEmpty
                                ? const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : null,
                          ),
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
                                const SizedBox(height: 4),
                                const Text(
                                  'View profile',
                                  style: TextStyle(
                                    color: AppColors.accentPrimary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: widget.onViewProfile,
                            icon: const Icon(
                              TablerIcons.dots,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static int? _indexOf(AppNavItem item) {
    final index = _destinationItems.indexOf(item);
    // AppNavItem.profile has no dedicated rail destination anymore (it's
    // reached via the avatar row below) — show no selection rather than
    // misleadingly highlighting Home.
    return index >= 0 ? index : null;
  }
}
