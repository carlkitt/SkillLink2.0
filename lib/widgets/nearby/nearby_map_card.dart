import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../constants.dart';

class NearbyMapCard extends StatelessWidget {
  final List<Map<String, dynamic>> posts;

  const NearbyMapCard({super.key, required this.posts});

  @override
  Widget build(BuildContext context) {
    final markers = posts
        .where((post) => post.containsKey('location') && post['location'] is Map<String, dynamic>)
        .map((post) {
          final location = (post['location'] as Map<String, dynamic>).cast<String, dynamic>();
          final latitude = (location['lat'] as num?)?.toDouble();
          final longitude = (location['lng'] as num?)?.toDouble();

          if (latitude == null || longitude == null) {
            return null;
          }

          return Marker(
            width: 40,
            height: 40,
            point: LatLng(latitude, longitude),
            builder: (context) => Container(
              decoration: BoxDecoration(
                color: const Color(0xFF534AB7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.location_on, color: Colors.white, size: 20),
            ),
          );
        })
        .whereType<Marker>()
        .toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 260,
        decoration: BoxDecoration(
          color: const Color(0xFF16151F),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF2A2838)),
        ),
        child: FlutterMap(
          options: MapOptions(
            center: markers.isNotEmpty ? markers.first.point : LatLng(14.5995, 120.9842),
            zoom: 13,
            minZoom: 3,
            maxZoom: 19,
          ),
          nonRotatedChildren: [
            SimpleAttributionWidget(
              source: const Text('OpenStreetMap contributors'),
              onTap: null,
              alignment: Alignment.bottomRight,
              backgroundColor: const Color.fromRGBO(0, 0, 0, 0.4),
            ),
          ],
          children: [
            TileLayer(
              urlTemplate: MAP_TILE_URL,
              userAgentPackageName: 'com.skilllink.app',
              retinaMode: true,
            ),
            if (markers.isNotEmpty) MarkerLayer(markers: markers),
          ],
        ),
      ),
    );
  }
}
