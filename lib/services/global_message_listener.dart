import 'package:flutter/widgets.dart';

import '../constants.dart';
import '../providers/auth_provider.dart';
import 'websocket_service.dart';

class GlobalMessageListener {
  final WebSocketService _socketService = WebSocketService();
  bool _initialized = false;

  void initialize() {
    if (_initialized) return;
    _initialized = true;
    AuthProvider.profileNotifier.addListener(_handleAuthChange);
    _handleAuthChange();
  }

  void dispose() {
    if (_initialized) {
      AuthProvider.profileNotifier.removeListener(_handleAuthChange);
      _initialized = false;
    }
    _socketService.disconnect();
  }

  void _handleAuthChange() {
    updateCurrentUserId();
    if (AuthProvider.isAuthenticated) {
      _connectMessagingSocket();
    } else {
      _socketService.disconnect();
    }
  }

  void updateCurrentUserId() {
    final userId = AuthProvider.userId;
    if (userId == null || userId.isEmpty) {
      debugPrint('GlobalMessageListener: user logged out or no user id.');
      return;
    }
    debugPrint('GlobalMessageListener: current user id set to $userId');
  }

  Future<void> _connectMessagingSocket() async {
    try {
      if (!_socketService.isMessageConnected) {
        await _socketService.connect(
          AppConfig.backendBaseUrl,
          namespace: '/messaging',
        );
      }
    } catch (_) {
      // Best-effort; the socket service will retry when resumed or when send is attempted.
    }
  }

  void onAppResume() {
    if (!AuthProvider.isAuthenticated) return;
    _connectMessagingSocket();
  }
}
