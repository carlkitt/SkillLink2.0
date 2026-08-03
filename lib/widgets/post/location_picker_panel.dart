import 'package:flutter/material.dart';

class LocationPickerPanel extends StatelessWidget {
  final bool requiresLocation;
  final Map<String, double>? location;
  final VoidCallback onPickLocation;

  const LocationPickerPanel({
    Key? key,
    required this.requiresLocation,
    this.location,
    required this.onPickLocation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16151F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A2838)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Location', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              if (requiresLocation)
                TextButton(
                  onPressed: onPickLocation,
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFF534AB7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Pin location'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (!requiresLocation) ...[
            const Icon(Icons.location_off, color: Color(0xFF5E5A72), size: 36),
            const SizedBox(height: 12),
            const Text('No location required', style: TextStyle(color: Color(0xFFB4B4C1))),
            const SizedBox(height: 4),
            const Text('Switch to Shop or Wanted to pin a location.', style: TextStyle(color: Color(0xFF6E6B80), fontSize: 12)),
          ] else if (location == null) ...[
            const Icon(Icons.place, color: Color(0xFF5E5A72), size: 36),
            const SizedBox(height: 12),
            const Text('Location not pinned yet', style: TextStyle(color: Color(0xFFB4B4C1))),
            const SizedBox(height: 4),
            const Text('Tap Pin location to choose where this post should appear.', style: TextStyle(color: Color(0xFF6E6B80), fontSize: 12)),
          ] else ...[
            const Icon(Icons.place, color: Color(0xFF534AB7), size: 36),
            const SizedBox(height: 12),
            Text('Pinned at ${location!['lat']?.toStringAsFixed(4)}, ${location!['lng']?.toStringAsFixed(4)}', style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 4),
            const Text('You can change the pinned location by tapping the button again.', style: TextStyle(color: Color(0xFF6E6B80), fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
