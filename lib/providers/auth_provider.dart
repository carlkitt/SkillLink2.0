/// Lightweight authentication state holder for the auth screens.
import 'package:flutter/foundation.dart';

class AuthProvider {
  static String? token;
  static String? userId;
  static Map<String, dynamic>? profile;

  // Notifier so UI widgets can listen to profile changes and rebuild.
  static final ValueNotifier<Map<String, dynamic>?> profileNotifier = ValueNotifier(null);

  static bool get isAuthenticated => token != null && token!.isNotEmpty;

  static void clear() {
    token = null;
    userId = null;
    profile = null;
    profileNotifier.value = null;
  }

}
