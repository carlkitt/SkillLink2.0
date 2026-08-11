import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/auth_guard.dart';
import '../../services/api_service.dart';
import '../../widgets/common/ui_effects.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/nearby/filter_panel.dart';
import '../../widgets/nearby/map_panel.dart';
import '../../widgets/nearby/nearby_post_card.dart';

/// Shared visual tokens for this screen. Keeping them here (rather than
/// scattering hex literals through the widget tree) makes the palette easy
/// to audit and re-tune in one place.
class _NearbyPalette {
  static const background = Color(0xFF0B0A12);
  static const accent = Color(0xFF6E5AE6); // primary — indigo-violet
  static const accentSoft = Color(0xFF6E5AE6);
  static const highlight = Color(0xFFFFB776); // warm counter-accent for badges
  static const danger = Color(0xFFFF6B6B);
  static const divider = Color(0xFF262436);
  static const textPrimary = Colors.white;
  static const textSecondary = Colors.white70;
  static const textFaint = Colors.white38;
}

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key, this.showAppNavigation = true});

  final bool showAppNavigation;

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  late TextEditingController _radiusController;
  final List<String> _skillOptions = [
    'All Skills',
    'Electrician',
    'Plumbing',
    'Tutoring',
    'Carpentry',
    'Delivery',
    'Cleaning',
    'Gardening',
  ];
  double _radiusKm = 5;
  LatLng? _currentLocation;
  String _currentPlace = 'Locating...';
  bool _locationLoading = true;
  bool _postsLoading = false;
  String? _locationError;

  // Unified client-side query (free text or selected skill suggestion).
  String _query = '';

  bool get _canUseGeocoding {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  String? _postsError;
  List<Map<String, dynamic>> _nearbyPosts = [];

  // Below this width the map and posts list stack vertically (phones,
  // narrow windows) — and the whole stacked layout scrolls as one page.
  // At or above it they sit side by side in a fixed-height layout.
  static const double _sideBySideBreakpoint = 760;

  @override
  void initState() {
    super.initState();
    if (!requireAuth(context)) return;
    _radiusController = TextEditingController(
      text: _radiusKm.toStringAsFixed(0),
    );
    _loadCurrentLocation();
  }

  @override
  void dispose() {
    _radiusController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredPosts {
    final q = _query.trim().toLowerCase();

    // Empty query: show only Shop and Wanted posts within radius.
    if (q.isEmpty) {
      final results = _nearbyPosts.where((post) {
        final raw = (post['type'] ?? post['postType'] ?? post['status'] ?? '')
            .toString()
            .toLowerCase();
        return raw.contains('shop') || raw.contains('wanted');
      }).toList();
      // Sort by distance ascending when available.
      results.sort((a, b) {
        final ad = (a['distanceKm'] as num?)?.toDouble();
        final bd = (b['distanceKm'] as num?)?.toDouble();
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
      return results;
    }

    // Non-empty query: match across all post types with lightweight
    // relevance buckets (title/skill > author > description). Within
    // each bucket sort by distance ascending.
    final matches = <Map<String, dynamic>>[];
    final bucketed = <int, List<Map<String, dynamic>>>{};
    for (var post in _nearbyPosts) {
      final title = (post['title'] ?? post['titleText'] ?? '')
          .toString()
          .toLowerCase();
      final description = (post['description'] ?? post['body'] ?? '')
          .toString()
          .toLowerCase();
      String skill;
      if (post['skill'] is String) {
        skill = (post['skill'] ?? '').toString().toLowerCase();
      } else if (post['skills'] is List &&
          (post['skills'] as List).isNotEmpty) {
        skill = (post['skills'] as List).first.toString().toLowerCase();
      } else {
        skill = '';
      }
      final author =
          (post['authorName'] ??
                  post['author']?['name'] ??
                  post['authorUsername'] ??
                  '')
              .toString()
              .toLowerCase();

      final inTitleOrSkill = title.contains(q) || skill.contains(q);
      final inAuthor = author.contains(q);
      final inDescription = description.contains(q);
      if (inTitleOrSkill || inAuthor || inDescription) {
        final bucket = inTitleOrSkill ? 0 : (inAuthor ? 1 : 2);
        bucketed.putIfAbsent(bucket, () => []).add(post);
      }
    }

    final ordered = <Map<String, dynamic>>[];
    for (var bucket in [0, 1, 2]) {
      final list = bucketed[bucket] ?? [];
      list.sort((a, b) {
        final ad = (a['distanceKm'] as num?)?.toDouble();
        final bd = (b['distanceKm'] as num?)?.toDouble();
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
      ordered.addAll(list);
    }

    return ordered;
  }

  Future<void> _loadCurrentLocation() async {
    setState(() {
      _locationLoading = true;
      _postsLoading = true;
      _locationError = null;
      _postsError = null;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          throw Exception('Location permission denied.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied forever.');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      final place = await _reverseGeocode(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _currentPlace = place;
        _locationLoading = false;
      });

      try {
        final nearbyPosts = await ApiService.fetchNearbyPosts(
          lat: position.latitude,
          lng: position.longitude,
          radiusKm: _radiusKm,
          skill: 'All Skills',
        );

        setState(() {
          _nearbyPosts = nearbyPosts;
          _postsLoading = false;
        });
      } catch (error) {
        setState(() {
          _postsLoading = false;
          _postsError = error.toString();
          _nearbyPosts = [];
        });
      }
    } catch (error) {
      setState(() {
        _locationLoading = false;
        _postsLoading = false;
        _locationError = error.toString();
        _currentPlace = 'Location unavailable';
        _nearbyPosts = [];
        _currentLocation = null;
      });
    }
  }

  Future<String> _reverseGeocode(double lat, double lng) async {
    if (!_canUseGeocoding) {
      return '$lat, $lng';
    }

    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return '$lat, $lng';
      final place = placemarks.first;
      return [
        place.locality,
        place.subLocality,
        place.country,
      ].where((part) => part != null && part.isNotEmpty).join(', ');
    } catch (_) {
      return '$lat, $lng';
    }
  }

  Future<void> _applyFilters() async {
    if (_currentLocation == null) {
      return;
    }

    setState(() {
      _postsLoading = true;
      _postsError = null;
    });

    try {
      final nearbyPosts = await ApiService.fetchNearbyPosts(
        lat: _currentLocation!.latitude,
        lng: _currentLocation!.longitude,
        radiusKm: _radiusKm,
        skill: 'All Skills',
      );

      setState(() {
        _nearbyPosts = nearbyPosts;
        _postsLoading = false;
      });
    } catch (error) {
      setState(() {
        _postsLoading = false;
        _postsError = error.toString();
      });
    }
  }

  void _onRadiusChanged(String value) {
    final parsed = double.tryParse(value);
    if (parsed != null && parsed > 0) {
      setState(() {
        _radiusKm = parsed;
      });
    }
  }

  void _onQueryChanged(String value) {
    setState(() {
      _query = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        final narrow = constraints.maxWidth < 420;
        final horizontalPadding = narrow ? 12.0 : 16.0;
        final sideBySide = constraints.maxWidth >= _sideBySideBreakpoint;
        // Phones stay in a comfortable single reading column; once there's
        // room for the two-panel layout, let it breathe a bit wider.
        final contentMaxWidth = sideBySide ? 1200.0 : 640.0;

        return Scaffold(
          backgroundColor: _NearbyPalette.background,
          body: SafeArea(
            child: Row(
              children: [
                if (!compact && widget.showAppNavigation)
                  AppNavigation(
                    activeItem: AppNavItem.nearby,
                    compact: compact,
                    onItemSelected: _handleNavSelection,
                    onViewProfile: _openProfile,
                  ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentMaxWidth),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 14.0,
                        ),
                        child: sideBySide
                            ? _buildWideLayout()
                            : _buildStackedLayout(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: compact && widget.showAppNavigation
              ? AppNavigation(
                  activeItem: AppNavItem.nearby,
                  useBottomNav: true,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                )
              : null,
        );
      },
    );
  }

  /// Desktop / wide layout: filter panel + a bounded Expanded region for
  /// the map-and-posts row. Plenty of vertical room in practice, so this
  /// keeps the original fixed layout rather than scrolling.
  Widget _buildWideLayout() {
    return Column(
      children: [
        FadeSlideIn(
          index: 0,
          child: FilterPanel(
            initialQuery: _query,
            radiusController: _radiusController,
            skillOptions: _skillOptions,
            onQueryChanged: _onQueryChanged,
            onRadiusChanged: _onRadiusChanged,
            isSearching: _postsLoading,
            onSearch: _applyFilters,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _locationLoading
                ? _buildLocationSkeleton(bounded: true)
                : _buildContentArea(bounded: true),
          ),
        ),
      ],
    );
  }

  /// Phone / narrow layout: the whole thing scrolls as a single page, so
  /// there's no fixed height budget to overflow regardless of how tall
  /// the filter panel or map get.
  Widget _buildStackedLayout() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          FadeSlideIn(
            index: 0,
            child: FilterPanel(
              initialQuery: _query,
              radiusController: _radiusController,
              skillOptions: _skillOptions,
              onQueryChanged: _onQueryChanged,
              onRadiusChanged: _onRadiusChanged,
              isSearching: _postsLoading,
              onSearch: _applyFilters,
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _locationLoading
                ? _buildLocationSkeleton(bounded: false)
                : _buildContentArea(bounded: false),
          ),
          // Small breathing room above the bottom nav bar.
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case AppNavItem.nearby:
        break;
      case AppNavItem.post:
        Navigator.of(context).pushReplacementNamed('/post');
        break;
      case AppNavItem.messages:
        Navigator.of(context).pushReplacementNamed('/messages');
        break;
      case AppNavItem.profile:
        Navigator.of(context).pushReplacementNamed('/profile');
        break;
    }
  }

  void _openProfile() {
    Navigator.of(context).pushReplacementNamed('/profile');
  }

  /// [bounded] = true means we're inside the desktop Expanded region, so
  /// posts lists can use Expanded/scrolling internally as before.
  /// [bounded] = false means we're inside the phone's SingleChildScrollView,
  /// so nothing here can rely on Expanded — lists use shrinkWrap and let
  /// the outer page scroll instead.
  Widget _buildContentArea({required bool bounded}) {
    final visiblePosts = _filteredPosts;

    final mapChild = FadeSlideIn(
      index: 1,
      child: MapPanel(
        currentLocation: _currentLocation,
        radiusKm: _radiusKm,
        posts: visiblePosts,
        onLocate: _loadCurrentLocation,
      ),
    );

    final postsChild = FadeSlideIn(
      index: 2,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: _postsLoading
            ? _buildPostsSkeleton(bounded: bounded)
            : _postsError != null
            ? _buildErrorState(_postsError!)
            : _buildPostsList(visiblePosts, bounded: bounded),
      ),
    );

    if (bounded) {
      return Row(
        key: const ValueKey('loaded-wide'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: mapChild),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: postsChild),
        ],
      );
    }

    // Stacked — lives inside an outer SingleChildScrollView, so nothing
    // here can rely on Expanded/bounded height.
    return Column(
      key: const ValueKey('loaded-stacked'),
      children: [mapChild, const SizedBox(height: 14), postsChild],
    );
  }

  Widget _buildLocationSkeleton({required bool bounded}) {
    if (bounded) {
      return Row(
        key: const ValueKey('loading-wide'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: LayoutBuilder(
              builder: (context, c) => ShimmerBox(
                height: c.maxHeight,
                borderRadius: const BorderRadius.all(Radius.circular(18)),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: _buildPostsSkeleton(bounded: true)),
        ],
      );
    }

    return Column(
      key: const ValueKey('loading'),
      children: [
        const ShimmerBox(
          height: 220,
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        const SizedBox(height: 14),
        _buildPostsSkeleton(bounded: false),
      ],
    );
  }

  Widget _buildPostsSkeleton({required bool bounded}) {
    final shimmerList = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
      children: List.generate(
        3,
        (_) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: ShimmerBox(
            height: 84,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
    );

    return GlassCard(
      key: ValueKey(
        bounded ? 'posts-skeleton-bounded' : 'posts-skeleton-scroll',
      ),
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      child: bounded
          ? SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: shimmerList,
            )
          : shimmerList,
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      key: const ValueKey('error'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _NearbyPalette.danger.withOpacity(0.12),
              ),
              child: const Icon(
                TablerIcons.wifi_off,
                color: _NearbyPalette.danger,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Couldn't load nearby posts",
              style: TextStyle(
                color: _NearbyPalette.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: const TextStyle(
                color: _NearbyPalette.textFaint,
                fontSize: 12.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                onPressed: _applyFilters,
                icon: const Icon(TablerIcons.refresh, size: 17),
                label: const Text('Try again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _NearbyPalette.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsList(
    List<Map<String, dynamic>> posts, {
    required bool bounded,
  }) {
    final itemCount = posts.length;

    Widget body;
    if (posts.isEmpty) {
      body = _buildEmptyState();
    } else {
      final list = ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: posts.length,
        shrinkWrap: !bounded,
        physics: bounded ? null : const NeverScrollableScrollPhysics(),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => FadeSlideIn(
          index: index,
          baseDelay: const Duration(milliseconds: 40),
          child: NearbyPostCard(post: posts[index], isNearest: index == 0),
        ),
      );
      body = list;
    }

    return GlassCard(
      key: ValueKey(bounded ? 'posts-list-bounded' : 'posts-list-scroll'),
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 12),
            child: Row(
              children: [
                const Text(
                  'Posts near you',
                  style: TextStyle(
                    color: _NearbyPalette.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Container(
                    key: ValueKey(itemCount),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _NearbyPalette.highlight.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _NearbyPalette.highlight.withOpacity(0.35),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '$itemCount',
                      style: const TextStyle(
                        color: _NearbyPalette.highlight,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: _NearbyPalette.divider, height: 1),
          if (bounded) Expanded(child: body) else body,
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasKeyword = _query.trim().isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _NearbyPalette.accent.withOpacity(0.12),
              ),
              child: Icon(
                hasKeyword ? TablerIcons.search_off : TablerIcons.map_pin_off,
                color: _NearbyPalette.accent,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasKeyword ? 'No matches for "$_query"' : 'No posts nearby yet',
              style: const TextStyle(
                color: _NearbyPalette.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hasKeyword
                  ? 'Try a different keyword or clear your search.'
                  : 'Widen your radius or try a different skill.',
              style: const TextStyle(
                color: _NearbyPalette.textFaint,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
