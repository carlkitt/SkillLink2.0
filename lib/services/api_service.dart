/// Minimal ApiService with stubbed methods used by the UI.
import 'dart:async';

class ApiService {
	/// Fetch paginated posts. Replace with real HTTP call.
	static Future<List<Map<String, dynamic>>> fetchPosts({int page = 1}) async {
		await Future.delayed(const Duration(milliseconds: 300));
		return <Map<String, dynamic>>[]; // TODO: wire real network call
	}

	/// Fetch trending skills.
	static Future<List<Map<String, dynamic>>> fetchTrendingSkills() async {
		await Future.delayed(const Duration(milliseconds: 200));
		return <Map<String, dynamic>>[]; // TODO: wire real network call
	}

	/// Fetch suggested users for "People You May Know".
	static Future<List<Map<String, dynamic>>> fetchSuggestedUsers() async {
		await Future.delayed(const Duration(milliseconds: 200));
		return <Map<String, dynamic>>[]; // TODO: wire real network call
	}

	/// Fetch recent activity list.
	static Future<List<Map<String, dynamic>>> fetchRecentActivity() async {
		await Future.delayed(const Duration(milliseconds: 200));
		return <Map<String, dynamic>>[]; // TODO: wire real network call
	}
}
