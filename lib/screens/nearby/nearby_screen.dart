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
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/nearby/filter_panel.dart';
import '../../widgets/nearby/map_panel.dart';
import '../../widgets/nearby/nearby_post_card.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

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
  String _selectedSkill = 'All Skills';
  double _radiusKm = 5;
  LatLng? _currentLocation;
  String _currentPlace = 'Locating...';
  bool _locationLoading = true;
  bool _postsLoading = false;
  String? _locationError;
  String? _postsError;
  List<Map<String, dynamic>> _nearbyPosts = [];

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
          skill: _selectedSkill,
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
        skill: _selectedSkill,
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        return Scaffold(
          backgroundColor: const Color(0xFF0D0C14),
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nearby'),
                const SizedBox(height: 4),
                if (_locationLoading)
                  const Text(
                    'Finding your location...',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  )
                else if (_locationError != null)
                  Text(
                    _locationError!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.redAccent,
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentPlace,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      if (_currentLocation != null)
                        Text(
                          '${_currentLocation!.latitude.toStringAsFixed(5)}, ${_currentLocation!.longitude.toStringAsFixed(5)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            elevation: 0,
            backgroundColor: const Color(0xFF0D0C14),
          ),
          body: SafeArea(
            child: Row(
              children: [
                AppNavRail(
                  activeItem: AppNavItem.nearby,
                  compact: compact,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    child: Column(
                      children: [
                        FilterPanel(
                          selectedSkill: _selectedSkill,
                          radiusController: _radiusController,
                          skillOptions: _skillOptions,
                          onSkillChanged: (value) =>
                              setState(() => _selectedSkill = value),
                          onRadiusChanged: _onRadiusChanged,
                          onSearch: _applyFilters,
                        ),
                        const SizedBox(height: 16),
                        if (_locationLoading)
                          const Expanded(
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else
                          Expanded(
                            child: Column(
                              children: [
                                MapPanel(
                                  currentLocation: _currentLocation,
                                  radiusKm: _radiusKm,
                                  posts: _nearbyPosts,
                                  onLocate: _loadCurrentLocation,
                                ),
                                const SizedBox(height: 14),
                                Expanded(
                                  child: _postsLoading
                                      ? const Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : _postsError != null
                                      ? _buildErrorState(_postsError!)
                                      : _buildPostsList(),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        break;
      case AppNavItem.nearby:
        break;
      case AppNavItem.post:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
        );
        break;
      case AppNavItem.messages:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MessagesScreen()),
        );
        break;
      case AppNavItem.profile:
        final userId = AuthProvider.userId ?? '';
        if (userId.isEmpty) {
          return;
        }
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
        );
        break;
    }
  }

  void _openProfile() {
    final userId = AuthProvider.userId ?? '';
    if (userId.isEmpty) {
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)));
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(TablerIcons.alert_circle, color: Colors.white70, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Failed to load nearby posts.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(color: Colors.white38, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _applyFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF534AB7),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList() {
    final itemCount = _nearbyPosts.length;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16151F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2A2838)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text(
                  'Posts near you',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF534AB7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$itemCount',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFF2A2838), height: 1),
          if (_nearbyPosts.isEmpty)
            Expanded(child: _buildEmptyState())
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _nearbyPosts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    NearbyPostCard(post: _nearbyPosts[index]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(TablerIcons.map_pin_off, color: Colors.white70, size: 52),
          SizedBox(height: 12),
          Text(
            'No nearby posts found.',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          SizedBox(height: 6),
          Text(
            'Try another skill or radius.',
            style: TextStyle(color: Colors.white38),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
