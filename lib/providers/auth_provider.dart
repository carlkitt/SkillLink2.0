/// Lightweight authentication state holder for the auth screens.
class AuthProvider {
  static String? token;
  static String? userId;
  static Map<String, dynamic>? profile;

  static bool get isAuthenticated => token != null && token!.isNotEmpty;

  static void clear() {
    token = null;
    userId = null;
    profile = null;
  }

}
