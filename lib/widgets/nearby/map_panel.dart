import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';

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
            width: 36,
            height: 36,
            point: LatLng(lat, lng),
            builder: (_) => Container(
              decoration: BoxDecoration(
                color: const Color(0xFF534AB7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                TablerIcons.location,
                color: Colors.white,
                size: 18,
              ),
            ),
          );
        })
        .whereType<Marker>()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.currentLocation ?? LatLng(14.5995, 120.9842);
    final circleRadiusMeters = widget.radiusKm * 1000;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF16151F),
          border: Border.all(color: const Color(0xFF2A2838)),
        ),
        height: 320,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                center: center,
                zoom: mapDefaultZoom.toDouble(),
                minZoom: 3,
                maxZoom: mapMaxZoom.toDouble(),
              ),
              nonRotatedChildren: [
                SimpleAttributionWidget(
                  source: const Text('OpenStreetMap contributors'),
                  onTap: null,
                  alignment: Alignment.bottomRight,
                  backgroundColor: const Color.fromRGBO(0, 0, 0, 0.3),
                ),
              ],
              children: [
                TileLayer(
                  urlTemplate: mapTileUrl,
                  userAgentPackageName: 'com.skilllink.app',
                  retinaMode: true,
                  maxNativeZoom: mapMaxNativeZoom,
                  maxZoom: mapMaxZoom.toDouble(),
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
                      builder: (context) => Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF534AB7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          TablerIcons.circle,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_postMarkers.isNotEmpty)
                  MarkerClusterLayerWidget(
                    options: MarkerClusterLayerOptions(
                      maxClusterRadius: 80,
                      size: const Size(40, 40),
                      fitBoundsOptions: const FitBoundsOptions(
                        padding: EdgeInsets.all(30),
                      ),
                      markers: _postMarkers,
                      builder: (context, markers) {
                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF534AB7),
                            shape: BoxShape.circle,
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
              top: 12,
              right: 12,
              child: Material(
                color: const Color.fromRGBO(13, 12, 20, 0.92),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: widget.onLocate,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: const [
                        Icon(
                          TablerIcons.viewport_narrow,
                          color: Colors.white70,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Locate me',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(13, 12, 20, 0.9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Zoom in to see streets & barangays',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Use the map controls to explore',
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
