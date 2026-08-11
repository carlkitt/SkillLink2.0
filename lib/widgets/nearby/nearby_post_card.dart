import 'package:flutter/material.dart';
import '../../services/navigation_service.dart';

class NearbyPostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final bool isNearest;

  const NearbyPostCard({super.key, required this.post, this.isNearest = false});

  @override
  Widget build(BuildContext context) {
    final title =
        post['title'] as String? ??
        post['titleText'] as String? ??
        'Nearby service';
    final description =
        (post['description'] as String?) ??
        (post['body'] as String?) ??
        'No description available.';
    String skill;
    if (post['skill'] is String && (post['skill'] as String).isNotEmpty) {
      skill = post['skill'] as String;
    } else if (post['skills'] is List && (post['skills'] as List).isNotEmpty) {
      skill = (post['skills'] as List).first.toString();
    } else {
      skill = 'General';
    }
    final distance = post['distanceKm'] as num?;
    final distanceText = distance != null
        ? '${distance.toStringAsFixed(1)} km away'
        : 'Distance unavailable';

    final author =
        (post['authorName'] as String?) ??
        (post['author']?['name']?.toString()) ??
        (post['authorUsername'] as String?) ??
        'Unknown';
    final authorId =
        (post['authorId'] ??
                post['author']?['id'] ??
                post['author']?['_id'] ??
                '')
            .toString();
    final status = post['status'] as String? ?? 'OPEN';
    final statusColor = status == 'WANTED'
        ? const Color(0xFFBB86FC)
        : const Color(0xFF534AB7);
    final rawLocation = post['location'];
    double? lat;
    double? lng;
    if (rawLocation is Map<String, dynamic>) {
      lat = (rawLocation['lat'] as num?)?.toDouble();
      lng = (rawLocation['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) {
        final coords = rawLocation['coordinates'];
        if (coords is List && coords.length >= 2) {
          lng = (coords[0] as num?)?.toDouble();
          lat = (coords[1] as num?)?.toDouble();
        }
      }
    }
    final coordsText = (lat != null && lng != null)
        ? '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}'
        : 'Location unavailable';

    return GestureDetector(
      onTap: post['id'] != null && post['id'].toString().isNotEmpty
          ? () => PostNavigationService.openPostDetail(
              context,
              postId: post['id'].toString(),
            )
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF16151F),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF2A2838)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: authorId.isNotEmpty
                      ? () => PostNavigationService.openProfile(
                          context,
                          userId: authorId,
                        )
                      : null,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF534AB7),
                    child: Text(
                      author.isNotEmpty ? author[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: authorId.isNotEmpty
                            ? () => PostNavigationService.openProfile(
                                context,
                                userId: authorId,
                              )
                            : null,
                        child: Text(
                          author,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        coordsText,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isNearest) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB776).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFFFB776).withOpacity(0.35),
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      'Nearest',
                      style: TextStyle(
                        color: Color(0xFFFFB776),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha((0.16 * 255).toInt()),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2838),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    skill,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
                const Spacer(),
                Text(
                  distanceText,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 0),
          ],
        ),
      ),
    );
  }
}
