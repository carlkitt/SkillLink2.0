import 'package:flutter/widgets.dart';

import '../providers/auth_provider.dart';

/// Synchronous auth check used by screens in `initState` to prevent
/// running their initial fetches when there is no auth token.
///
/// Returns true when a valid token exists. When false, the function will
/// schedule a route replacement to the Sign In screen ('/login') and
/// return false immediately so callers can skip further work.
bool requireAuth(BuildContext context) {
  if (AuthProvider.isAuthenticated) return true;

  // Defer navigation until after the current frame to avoid calling
  // Navigator during widget build/initState synchronously.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Navigator.of(context).pushReplacementNamed('/login');
  });

  return false;
}
