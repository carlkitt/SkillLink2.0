import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';
import 'post_map_popup.dart';

class MapPanel extends StatefulWidget {
  final LatLng? currentLocation;
  final double radiusKm;
  final List<Map<String, dynamic>> posts;
  final VoidCallback onLocate;

  const MapPanel({
    super.key,
    required this.currentLocation,
    required this.radiusKm,
    required this.posts,
    required this.onLocate,
  });

  @override
  State<MapPanel> createState() => _MapPanelState();
}

class _MapPanelState extends State<MapPanel> {
  final MapController _mapController = MapController();

  @override
  void didUpdateWidget(covariant MapPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentLocation != null &&
        widget.currentLocation != oldWidget.currentLocation) {
      _mapController.move(widget.currentLocation!, mapDefaultZoom.toDouble());
    }
  }

  List<Marker> get _postMarkers {
    return widget.posts
        .where((post) => post['location'] is Map<String, dynamic>)
        .map((post) {
          final location = (post['location'] as Map<String, dynamic>)
              .cast<String, dynamic>();
          final lat = (location['lat'] as num?)?.toDouble();
          final lng = (location['lng'] as num?)?.toDouble();
          if (lat == null || lng == null) return null;
          return Marker(
            width: 42,
            height: 42,
            point: LatLng(lat, lng),
            child: _PostPin(post: post),
          );
        })
        .whereType<Marker>()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isPhone = width < 400;
    final panelHeight = isPhone ? 220.0 : 320.0;
    final locateFontSize = isPhone ? 12.0 : 14.0;
    final hintFontSize = isPhone ? 11.0 : 12.0;

    final center = widget.currentLocation ?? LatLng(14.5995, 120.9842);
    final circleRadiusMeters = widget.radiusKm * 1000;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.98 + (0.02 * t), child: child),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF16151F),
            border: Border.all(color: const Color(0xFF2A2838)),
          ),
          height: panelHeight,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: mapDefaultZoom.toDouble(),
                  minZoom: 3,
                  maxZoom: mapMaxZoom.toDouble(),
                  backgroundColor: Colors.black,
                ),
                children: [
                  TileLayer(
                    urlTemplate: mapTileUrl,
                    subdomains: const ['a', 'b', 'c', 'd'],
                    userAgentPackageName: 'com.skilllink.app',
                    tileSize: 256,
                    retinaMode: false,
                    maxNativeZoom: mapMaxNativeZoom,
                    maxZoom: mapMaxZoom.toDouble(),
                  ),
                  SimpleAttributionWidget(
                    source: const Text('OpenStreetMap contributors'),
                    onTap: null,
                    alignment: Alignment.bottomRight,
                    backgroundColor: const Color.fromRGBO(0, 0, 0, 0.3),
                  ),
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: center,
                        radius: circleRadiusMeters,
                        useRadiusInMeter: true,
                        borderColor: const Color.fromRGBO(179, 136, 255, 0.35),
                        color: const Color.fromRGBO(179, 136, 255, 0.14),
                        borderStrokeWidth: 2,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        width: 46,
                        height: 46,
                        point: center,
                        child: const _PulsingSelfMarker(),
                      ),
                    ],
                  ),
                  if (_postMarkers.isNotEmpty)
                    MarkerClusterLayerWidget(
                      options: MarkerClusterLayerOptions(
                        maxClusterRadius: 80,
                        size: const Size(40, 40),
                        markers: _postMarkers,
                        builder: (context, markers) {
                          return Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF534AB7),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF534AB7,
                                  ).withOpacity(0.5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Text(
                              markers.length.toString(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
              Positioned(
                top: isPhone ? 8 : 12,
                right: isPhone ? 8 : 12,
                child: Material(
                  color: const Color.fromRGBO(13, 12, 20, 0.92),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: widget.onLocate,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isPhone ? 10 : 12,
                        vertical: isPhone ? 8 : 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            TablerIcons.viewport_narrow,
                            color: Colors.white70,
                            size: isPhone ? 15 : 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Locate me',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: locateFontSize,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: isPhone ? 8 : 12,
                left: isPhone ? 8 : 12,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isPhone ? 10 : 12,
                    vertical: isPhone ? 8 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(13, 12, 20, 0.9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPhone
                            ? 'Zoom in for streets'
                            : 'Zoom in to see streets & barangays',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: hintFontSize,
                        ),
                      ),
                      if (!isPhone) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'Tap a pin to view details',
                          style: TextStyle(color: Colors.white38, fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingSelfMarker extends StatefulWidget {
  const _PulsingSelfMarker();

  @override
  State<_PulsingSelfMarker> createState() => _PulsingSelfMarkerState();
}

class _PulsingSelfMarkerState extends State<_PulsingSelfMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: (1 - t).clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 1 + (t * 1.6),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF534AB7).withOpacity(0.35),
                  ),
                ),
              ),
            ),
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Color(0xFF534AB7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                TablerIcons.circle,
                color: Colors.white,
                size: 14,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PostPin extends StatefulWidget {
  final Map<String, dynamic> post;

  const _PostPin({required this.post});

  @override
  State<_PostPin> createState() => _PostPinState();
}

class _PostPinState extends State<_PostPin> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () => showPostInfoPopup(context, widget.post),
      child: AnimatedScale(
        scale: _pressed ? 0.85 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF534AB7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF534AB7).withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            TablerIcons.location,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }
}
