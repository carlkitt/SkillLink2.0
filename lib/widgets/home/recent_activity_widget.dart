import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class RecentActivityWidget extends StatelessWidget {
  const RecentActivityWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Activity', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: ApiService.fetchRecentActivity(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const SizedBox(height: 48, child: Center(child: CircularProgressIndicator()));
                }
                if (snap.hasError) {
                  return Row(children: [const Text('Failed to load'), const SizedBox(width: 8), ElevatedButton(onPressed: () => null, child: const Text('Retry'))]);
                }
                final items = snap.data ?? [];
                if (items.isEmpty) return const Text('No recent activity');
                return Column(
                  children: items.map((it) => ListTile(title: Text(it['text'] ?? ''), dense: true)).toList(),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
