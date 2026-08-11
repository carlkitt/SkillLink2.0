import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../common/ui_effects.dart';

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
      color: const Color(0xFF16151F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trending Skills',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Column(
                    children: List.generate(
                      4,
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ShimmerLine(
                          height: 26,
                          widthFactor: 0.5 + (i % 3) * 0.15,
                        ),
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
                    'No trending skills',
                    style: TextStyle(color: Colors.white54),
                  );
                }
                return Column(
                  children: List.generate(items.length, (i) {
                    final it = items[i];
                    final name = it['name'] ?? 'skill';
                    final count = it['count'] ?? it['posts'];
                    return FadeSlideIn(
                      index: i,
                      baseDelay: const Duration(milliseconds: 40),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2340),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                name,
                                style: const TextStyle(
                                  color: Color(0xFFB794F6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (count != null)
                              Text(
                                '$count posts',
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 12,
                                ),
                              ),
                          ],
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
