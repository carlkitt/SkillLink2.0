import 'package:flutter/material.dart';
import '../../services/api_service.dart';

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
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Activity', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const SizedBox(height: 48, child: Center(child: CircularProgressIndicator()));
                }
                if (snap.hasError) {
                  return Row(children: [const Text('Failed to load'), const SizedBox(width: 8), ElevatedButton(onPressed: _retry, child: const Text('Retry'))]);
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
