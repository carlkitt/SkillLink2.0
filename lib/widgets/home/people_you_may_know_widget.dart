import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../common/ui_effects.dart';

class PeopleYouMayKnowWidget extends StatefulWidget {
  const PeopleYouMayKnowWidget({Key? key}) : super(key: key);

  @override
  State<PeopleYouMayKnowWidget> createState() => _PeopleYouMayKnowWidgetState();
}

class _PeopleYouMayKnowWidgetState extends State<PeopleYouMayKnowWidget> {
  late Future<List<Map<String, dynamic>>> _future;
  final Set<String> _followed = {};

  static const _accent = Color(0xFF8B5CF6);

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchSuggestedUsers();
  }

  void _retry() {
    setState(() {
      _future = ApiService.fetchSuggestedUsers();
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
              'People You May Know',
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
                      3,
                      (i) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: const [
                            ShimmerBox(
                              height: 36,
                              width: 36,
                              borderRadius: BorderRadius.all(
                                Radius.circular(18),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: ShimmerLine(height: 12, widthFactor: 0.7),
                            ),
                          ],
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
                final users = snap.data ?? [];
                if (users.isEmpty) {
                  return const Text(
                    'No suggestions right now',
                    style: TextStyle(color: Colors.white54),
                  );
                }
                return Column(
                  children: List.generate(users.length, (i) {
                    final u = users[i];
                    final name = (u['name'] ?? 'User') as String;
                    final role = u['role'] ?? 'User';
                    final id = (u['id'] ?? name).toString();
                    final following = _followed.contains(id);
                    return FadeSlideIn(
                      index: i,
                      baseDelay: const Duration(milliseconds: 50),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          ),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          role,
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: following
                                  ? Colors.transparent
                                  : _accent,
                              side: const BorderSide(color: _accent),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                if (following) {
                                  _followed.remove(id);
                                } else {
                                  _followed.add(id);
                                }
                              });
                            },
                            child: Text(
                              following ? 'Following' : 'Follow',
                              style: TextStyle(
                                color: following ? _accent : Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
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
