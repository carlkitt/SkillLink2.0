import 'dart:convert';

/// Placeholder authentication state container.
/// Replace with a real provider or auth service once auth wiring is available.
class AuthProvider {
  static String? _token;
  static String? _userId;

  static String? get token => _token;

  static set token(String? value) {
    if (_token != value) {
      _token = value;
      _userId = null;
    }
  }

  static String? get userId {
    if (_userId != null) return _userId;
    return _userId = _extractUserIdFromToken();
  }

  static set userId(String? value) {
    _userId = value;
  }

  static String? _extractUserIdFromToken() {
    final tokenValue = token;
    if (tokenValue == null) return null;

    final parts = tokenValue.split('.');
    if (parts.length != 3) return null;

    try {
      final payload = utf8.decode(base64Url.decode(_normalizeBase64(parts[1])));
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return (decoded['sub'] ?? decoded['userId'] ?? decoded['id'])
            ?.toString();
      }
    } catch (_) {
      // Not a JWT or payload not readable.
    }
    return null;
  }

  static String _normalizeBase64(String input) {
    var normalized = input.replaceAll('-', '+').replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    return normalized;
  }
}
