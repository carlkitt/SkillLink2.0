import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class PeopleYouMayKnowWidget extends StatelessWidget {
  const PeopleYouMayKnowWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('People You May Know', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: ApiService.fetchSuggestedUsers(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const SizedBox(height: 72, child: Center(child: CircularProgressIndicator()));
                }
                if (snap.hasError) {
                  return Row(children: [const Text('Failed to load'), const SizedBox(width: 8), ElevatedButton(onPressed: () => null, child: const Text('Retry'))]);
                }
                final users = snap.data ?? [];
                if (users.isEmpty) return const Text('No suggestions right now');
                return Column(
                  children: users.map((u) {
                    final name = u['name'] ?? 'User';
                    final role = u['role'] ?? 'User';
                    return ListTile(
                      leading: CircleAvatar(child: Text((name as String)[0])),
                      title: Text(name),
                      subtitle: Text(role),
                      trailing: ElevatedButton(onPressed: () {}, child: const Text('Follow')),
                    );
                  }).toList(),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
