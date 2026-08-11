import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../providers/auth_provider.dart';

class ApiService {
  static void _setAuthProfile(Map<String, dynamic>? profile) {
    AuthProvider.profile = profile;
    AuthProvider.userId =
        profile?['id']?.toString() ?? profile?['_id']?.toString();
    AuthProvider.profileNotifier.value = profile;
  }

  static Future<void> restoreAuthSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null || token.isEmpty) {
      AuthProvider.clear();
      return;
    }

    AuthProvider.token = token;
    try {
      final currentUser = await fetchCurrentUser();
      _setAuthProfile(currentUser);
    } catch (_) {
      AuthProvider.clear();
      await prefs.remove('auth_token');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    AuthProvider.clear();
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/auth/login');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response.body) ?? 'Unable to sign in.',
      );
    }

    final decoded = _decodeJsonMap(response.body);
    final token = decoded['token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('No auth token received.');
    }

    AuthProvider.token = token;
    AuthProvider.profile = decoded['user'] is Map
        ? Map<String, dynamic>.from(decoded['user'] as Map)
        : null;
    AuthProvider.userId =
        AuthProvider.profile?['id']?.toString() ??
        AuthProvider.profile?['_id']?.toString();
    AuthProvider.profileNotifier.value = AuthProvider.profile;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    return decoded;
  }

  static Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/auth/signup');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode != 201) {
      throw Exception(
        _extractErrorMessage(response.body) ?? 'Unable to create account.',
      );
    }

    final decoded = _decodeJsonMap(response.body);
    final token = decoded['token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('No auth token received.');
    }

    AuthProvider.token = token;
    AuthProvider.profile = decoded['user'] is Map
        ? Map<String, dynamic>.from(decoded['user'] as Map)
        : null;
    AuthProvider.userId =
        AuthProvider.profile?['id']?.toString() ??
        AuthProvider.profile?['_id']?.toString();
    AuthProvider.profileNotifier.value = AuthProvider.profile;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    return decoded;
  }

  static Map<String, dynamic> _decodeJsonMap(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected auth response.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  static String? _extractErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } catch (_) {
      // Ignore parse failures and fall back to a generic error.
    }
    return null;
  }

  /// Fetch paginated posts from the backend.
  static Future<List<Map<String, dynamic>>> fetchPosts({int page = 1}) async {
    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/posts',
    ).replace(queryParameters: {'page': page.toString()});
    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load posts (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Unexpected posts response.');
    }

    return decoded
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  /// Fetch profile metadata by user id.
  static Future<Map<String, dynamic>> fetchUserById(String userId) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/users/$userId');
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.get(uri, headers: headers);
    if (response.statusCode != 200) {
      throw Exception('Failed to load user profile (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('Unexpected user profile response.');
    }

    final profile = Map<String, dynamic>.from(decoded);
    if (profile['id'] == null) {
      profile['id'] = userId;
    }
    return profile;
  }

  /// Fetch current authenticated user's profile.
  static Future<Map<String, dynamic>> fetchCurrentUser() async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/users/me');
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.get(uri, headers: headers);
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load current user profile (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('Unexpected current user response.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  /// Update the current authenticated user's profile.
  static Future<Map<String, dynamic>> updateCurrentUser(
    Map<String, dynamic> updates,
  ) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/users/me');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.patch(
      uri,
      headers: headers,
      body: jsonEncode(updates),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update profile (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('Unexpected update profile response.');
    }

    final profile = Map<String, dynamic>.from(decoded);
    AuthProvider.profile = profile;
    AuthProvider.userId =
        profile['id']?.toString() ?? profile['_id']?.toString();
    AuthProvider.profileNotifier.value = profile;

    return profile;
  }

  /// Fetch posts belonging to a given user.
  static Future<List<Map<String, dynamic>>> fetchUserPosts(
    String userId,
  ) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/users/$userId/posts');
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.get(uri, headers: headers);
    if (response.statusCode != 200) {
      throw Exception('Failed to load user posts (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Unexpected user posts response.');
    }

    return decoded
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  static Future<void> followUser(String userId) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/users/$userId/follow');
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.post(uri, headers: headers);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to follow user (${response.statusCode}).');
    }
  }

  static Future<void> unfollowUser(String userId) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/users/$userId/follow');
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.delete(uri, headers: headers);
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to unfollow user (${response.statusCode}).');
    }
  }

  /// Fetch nearby posts based on current location, radius, and skill.
  static Future<List<Map<String, dynamic>>> fetchNearbyPosts({
    double lat = 14.5995,
    double lng = 120.9842,
    double radiusKm = 5,
    String skill = 'All Skills',
  }) async {
    final queryParameters = {
      'lat': lat.toString(),
      'lng': lng.toString(),
      'radiusKm': radiusKm.toString(),
    };

    if (skill.isNotEmpty && skill != 'All Skills') {
      queryParameters['skill'] = skill;
    }

    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/posts/nearby',
    ).replace(queryParameters: queryParameters);
    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load nearby posts (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Unexpected nearby posts response.');
    }

    return decoded.map<Map<String, dynamic>>((item) {
      final post = Map<String, dynamic>.from(item as Map);
      Map<String, dynamic>? location;
      if (post['location'] is Map) {
        location = Map<String, dynamic>.from(post['location'] as Map);
      }

      double? itemLat;
      double? itemLng;
      if (location != null) {
        if (location.containsKey('lat') && location.containsKey('lng')) {
          itemLat = (location['lat'] as num?)?.toDouble();
          itemLng = (location['lng'] as num?)?.toDouble();
        } else if (location['coordinates'] is List &&
            (location['coordinates'] as List).length >= 2) {
          final coords = location['coordinates'] as List;
          itemLng = (coords[0] as num?)?.toDouble();
          itemLat = (coords[1] as num?)?.toDouble();
          location = {
            'lat': itemLat,
            'lng': itemLng,
            'type': location['type'],
            'coordinates': coords,
          };
          post['location'] = location;
        }
      }

      if (itemLat != null && itemLng != null) {
        post['distanceKm'] = _distanceBetweenKm(lat, lng, itemLat, itemLng);
      }
      return post;
    }).toList();
  }

  static double _distanceBetweenKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) => degrees * pi / 180;

  /// Search for skills matching a query, for autocomplete fields (e.g. the
  /// Nearby screen's skill filter). Returns up to a handful of matching
  /// skill names, most relevant first. Backend endpoint: GET /skills/search?q=
  static Future<List<String>> searchSkills(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/skills/search',
    ).replace(queryParameters: {'q': query});
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    try {
      final response = await http.get(uri, headers: headers);
      if (response.statusCode != 200) {
        throw Exception('Failed to search skills (${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw Exception('Unexpected skill search response.');
      }

      return decoded.map((s) => s.toString()).toList();
    } catch (error) {
      throw Exception('Failed to search skills: $error');
    }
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

  /// Create a new post with optional location and uploaded image URLs.
  static Future<List<Map<String, dynamic>>> fetchConversations() async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/conversations');
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    final response = await http.get(uri, headers: headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load conversations (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Unexpected conversations response.');
    }

    return decoded
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  static Future<List<Map<String, dynamic>>> fetchConversationMessages(
    String conversationId,
  ) async {
    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/conversations/$conversationId/messages',
    );
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    final response = await http.get(uri, headers: headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load messages (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Unexpected messages response.');
    }

    return decoded
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  static Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/users/search?q=${Uri.encodeQueryComponent(query)}&limit=20',
    );
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.get(uri, headers: headers);
    if (response.statusCode != 200) {
      throw Exception('Failed to search users (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Unexpected user search response.');
    }

    return decoded
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  static Future<Map<String, dynamic>> findOrCreateConversation(
    String otherUserId,
  ) async {
    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/conversations/find-or-create',
    );
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode({'userId': otherUserId}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to start conversation (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected conversation response.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  /// Fetch application requests for the current user with optional status.
  static Future<List<Map<String, dynamic>>> fetchApplications({
    String status = '',
  }) async {
    final queryParameters = <String, String>{};
    if (status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/requests/applications',
    ).replace(queryParameters: queryParameters);
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.get(uri, headers: headers);
    if (response.statusCode != 200) {
      throw Exception('Failed to load applications (${response.statusCode}).');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to parse applications response: $e');
    }
    if (decoded is! List) {
      throw Exception('Unexpected applications response.');
    }

    return decoded
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  /// Fetch hire requests for the current user with optional status.
  static Future<List<Map<String, dynamic>>> fetchHireRequests({
    String status = '',
  }) async {
    final queryParameters = <String, String>{};
    if (status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/requests/hire-requests',
    ).replace(queryParameters: queryParameters);
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.get(uri, headers: headers);
    if (response.statusCode != 200) {
      throw Exception('Failed to load hire requests (${response.statusCode}).');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to parse hire requests response: $e');
    }
    if (decoded is! List) {
      throw Exception('Unexpected hire requests response.');
    }

    return decoded
        .map<Map<String, dynamic>>(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  /// Update an existing request's status.
  static Future<Map<String, dynamic>> updateRequestStatus(
    String requestId,
    String status,
  ) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/requests/$requestId');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.patch(
      uri,
      headers: headers,
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update request status (${response.statusCode}).',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to parse update request response: $e');
    }
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected update request response.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  static Future<Map<String, dynamic>> fetchPostById(String postId) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/posts/$postId');
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.get(uri, headers: headers);
    if (response.statusCode != 200) {
      throw Exception('Failed to load post (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('Unexpected post response.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  static Future<Map<String, dynamic>> createComment(
    String postId,
    String text,
  ) async {
    if (postId.trim().isEmpty) {
      throw ArgumentError('Post id cannot be empty.');
    }
    if (text.trim().isEmpty) {
      throw ArgumentError('Comment text cannot be empty.');
    }

    final uri = Uri.parse('${AppConfig.backendBaseUrl}/posts/$postId/comments');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode({'text': text}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create comment (${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw Exception('Unexpected create comment response.');
      }

      return Map<String, dynamic>.from(decoded);
    } catch (error) {
      throw Exception('Failed to create comment: $error');
    }
  }

  static Future<Map<String, dynamic>> replyComment(
    String commentId,
    String text, {
    String? postId,
  }) async {
    if (commentId.trim().isEmpty) {
      throw ArgumentError('Comment id cannot be empty.');
    }
    if (text.trim().isEmpty) {
      throw ArgumentError('Comment text cannot be empty.');
    }

    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/comments/$commentId/reply',
    );
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final body = {'text': text};
    if (postId != null && postId.isNotEmpty) {
      body['post'] = postId;
    }

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to reply to comment (${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw Exception('Unexpected reply comment response.');
      }

      return Map<String, dynamic>.from(decoded);
    } catch (error) {
      throw Exception('Failed to reply to comment: $error');
    }
  }

  static Future<Map<String, dynamic>> likeComment(String commentId) async {
    if (commentId.trim().isEmpty) {
      throw ArgumentError('Comment id cannot be empty.');
    }

    final uri = Uri.parse(
      '${AppConfig.backendBaseUrl}/comments/$commentId/like',
    );
    final headers = <String, String>{'Accept': 'application/json'};
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.post(uri, headers: headers);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to like comment (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('Unexpected like comment response.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  static Future<Map<String, dynamic>> createPost({
    required String type,
    required List<String> tags,
    required String message,
    List<String> imageUrls = const [],
    Map<String, double>? location,
  }) async {
    final uri = Uri.parse('${AppConfig.backendBaseUrl}/posts');
    final body = {
      'type': type,
      'skills': tags,
      'body': message,
      'images': imageUrls,
    };

    if (location != null) {
      final lat = location['lat'];
      final lng = location['lng'];
      if (lat != null && lng != null) {
        body['location'] = {
          'type': 'Point',
          'coordinates': [lng, lat],
        };
      } else {
        body['location'] = location;
      }
    }

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final authToken = AuthProvider.token;
    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create post (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected create post response.');
    }

    return decoded;
  }
}
