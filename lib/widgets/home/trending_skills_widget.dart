import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class TrendingSkillsWidget extends StatefulWidget {
  const TrendingSkillsWidget({Key? key}) : super(key: key);

  @override
  State<TrendingSkillsWidget> createState() => _TrendingSkillsWidgetState();
}

class _TrendingSkillsWidgetState extends State<TrendingSkillsWidget> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchTrendingSkills();
  }

  void _retry() {
    setState(() {
      _future = ApiService.fetchTrendingSkills();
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
            const Text('Trending Skills', style: TextStyle(fontWeight: FontWeight.bold)),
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
                if (items.isEmpty) {
                  return const Text('No trending skills');
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: items.map((it) => Chip(label: Text(it['name'] ?? 'skill'))).toList(),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
