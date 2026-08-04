import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../common/ui_effects.dart';

class RecentActivityWidget extends StatefulWidget {
  const RecentActivityWidget({Key? key}) : super(key: key);

  @override
  State<RecentActivityWidget> createState() => _RecentActivityWidgetState();
}

class _RecentActivityWidgetState extends State<RecentActivityWidget> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchRecentActivity();
  }

  void _retry() {
    setState(() {
      _future = ApiService.fetchRecentActivity();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF16151F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Column(
                    children: List.generate(
                      2,
                      (i) => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: ShimmerLine(height: 12, widthFactor: 0.8),
                      ),
                    ),
                  );
                }
                if (snap.hasError) {
                  return Row(
                    children: [
                      const Text(
                        'Failed to load',
                        style: TextStyle(color: Colors.white54),
                      ),
                      const SizedBox(width: 8),
                      TextButton(onPressed: _retry, child: const Text('Retry')),
                    ],
                  );
                }
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const Text(
                    'No recent activity',
                    style: TextStyle(color: Colors.white54),
                  );
                }
                return Column(
                  children: List.generate(items.length, (i) {
                    final it = items[i];
                    return FadeSlideIn(
                      index: i,
                      baseDelay: const Duration(milliseconds: 50),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(
                          Icons.circle,
                          size: 8,
                          color: Color(0xFF8B5CF6),
                        ),
                        title: Text(
                          it['text'] ?? '',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
