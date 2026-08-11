import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../widgets/navigation/app_nav_rail.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 4);
  }

  AppNavItem get _activeItem {
    switch (_selectedIndex) {
      case 0:
        return AppNavItem.home;
      case 1:
        return AppNavItem.nearby;
      case 2:
        return AppNavItem.post;
      case 3:
        return AppNavItem.messages;
      case 4:
        return AppNavItem.profile;
      default:
        return AppNavItem.home;
    }
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        setState(() => _selectedIndex = 0);
        break;
      case AppNavItem.nearby:
        setState(() => _selectedIndex = 1);
        break;
      case AppNavItem.post:
        setState(() => _selectedIndex = 2);
        break;
      case AppNavItem.messages:
        setState(() => _selectedIndex = 3);
        break;
      case AppNavItem.profile:
        setState(() => _selectedIndex = 4);
        break;
    }
  }

  void _openProfile() {
    setState(() => _selectedIndex = 4);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;

        return Scaffold(
          backgroundColor: const Color(0xFF0D0C14),
          body: SafeArea(
            child: Row(
              children: [
                if (!compact)
                  AppNavigation(
                    activeItem: _activeItem,
                    compact: compact,
                    onItemSelected: _handleNavSelection,
                    onViewProfile: _openProfile,
                  ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: [
                      HomeScreen(showAppNavigation: false),
                      NearbyScreen(showAppNavigation: false),
                      CreatePostScreen(showAppNavigation: false),
                      MessagesScreen(showAppNavigation: false),
                      ProfileScreen(
                        userId: AuthProvider.userId ?? '',
                        showAppNavigation: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: compact
              ? AppNavigation(
                  activeItem: _activeItem,
                  useBottomNav: true,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                )
              : null,
        );
      },
    );
  }
}
