import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../providers/auth_provider.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();

  factory WebSocketService() => _instance;

  final StreamController<Map<String, dynamic>> _messageController =
      StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _presenceController =
      StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _readReceiptController =
      StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _callController =
      StreamController.broadcast();

  IO.Socket? _messageSocket;
  IO.Socket? _callSocket;
  bool _messageConnected = false;
  bool _callConnected = false;
  final List<Map<String, dynamic>> _pendingMessages = [];

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  Stream<Map<String, dynamic>> get presenceUpdates =>
      _presenceController.stream;
  Stream<Map<String, dynamic>> get readReceipts =>
      _readReceiptController.stream;
  Stream<Map<String, dynamic>> get callEvents => _callController.stream;

  bool get isMessageConnected => _messageConnected;
  bool get isCallConnected => _callConnected;

  WebSocketService._internal();

  Future<void> connect(
    String url, {
    String namespace = '',
    bool forCall = false,
  }) async {
    final connectionUrl = '$url$namespace';
    final authToken = AuthProvider.token ?? '';

    final socket = IO.io(
      connectionUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setExtraHeaders({
            if (authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
          })
          .setQuery({'token': authToken})
          .build(),
    );

    final connectedCompleter = Completer<void>();

    void emitMessageEvent(dynamic event, String eventName) {
      if (event is Map) {
        final payload = Map<String, dynamic>.from(event);
        payload['_event'] = eventName;
        try {
          if (!_messageController.isClosed) {
            _messageController.add(payload);
          }
        } catch (e) {
          // Controller may be closed concurrently during hot reload or
          // transient shutdown; swallow to avoid crashing the app.
        }
      }
    }

    void emitReadReceiptEvent(dynamic event, String eventName) {
      if (event is Map) {
        final payload = Map<String, dynamic>.from(event);
        payload['_event'] = eventName;
        try {
          if (!_readReceiptController.isClosed) {
            _readReceiptController.add(payload);
          }
        } catch (e) {}
      }
    }

    void emitPresenceEvent(dynamic event, String eventName) {
      if (event is Map) {
        final payload = Map<String, dynamic>.from(event);
        payload['_event'] = eventName;
        try {
          if (!_presenceController.isClosed) {
            _presenceController.add(payload);
          }
        } catch (e) {}
      }
    }

    void emitCallEvent(dynamic event, String eventName) {
      if (event is Map) {
        final payload = Map<String, dynamic>.from(event);
        payload['_event'] = eventName;
        try {
          if (!_callController.isClosed) {
            _callController.add(payload);
          }
        } catch (e) {}
      }
    }

    socket.on('connect', (_) {
      if (forCall) {
        _callConnected = true;
      } else {
        _messageConnected = true;
        _flushPendingMessages();
      }
      if (!connectedCompleter.isCompleted) {
        connectedCompleter.complete();
      }
    });

    socket.on('connect_error', (error) {
      if (!connectedCompleter.isCompleted) {
        connectedCompleter.completeError(error);
      }
    });

    socket.on('disconnect', (_) {
      if (forCall) {
        _callConnected = false;
      } else {
        _messageConnected = false;
      }
    });

    if (!forCall) {
      socket.on('message:sent', (data) => emitMessageEvent(data, 'message:sent'));
      socket.on('receiveMessage', (data) => emitMessageEvent(data, 'receiveMessage'));
      socket.on('message:delivered', (data) => emitMessageEvent(data, 'message:delivered'));
      socket.on('messageDelivered', (data) => emitMessageEvent(data, 'messageDelivered'));
      socket.on('message:read', (data) => emitReadReceiptEvent(data, 'message:read'));
      socket.on('messageRead', (data) => emitReadReceiptEvent(data, 'messageRead'));
      socket.on('presence:update', (data) => emitPresenceEvent(data, 'presence:update'));
      socket.on('userOnline', (data) => emitPresenceEvent(data, 'userOnline'));
      socket.on('userOffline', (data) => emitPresenceEvent(data, 'userOffline'));
      socket.on('typing', (data) => emitPresenceEvent(data, 'typing'));
      socket.on('stopTyping', (data) => emitPresenceEvent(data, 'stopTyping'));
    } else {
      socket.on('call:offer', (data) => emitCallEvent(data, 'call:offer'));
      socket.on('call:answer', (data) => emitCallEvent(data, 'call:answer'));
      socket.on('ice_candidate', (data) => emitCallEvent(data, 'ice_candidate'));
      socket.on('call:end', (data) => emitCallEvent(data, 'call:end'));
      socket.on('call:cancelled', (data) => emitCallEvent(data, 'call:cancelled'));
      socket.on('call:rejected', (data) => emitCallEvent(data, 'call:rejected'));
      socket.on('peer:disconnected', (data) => emitCallEvent(data, 'peer:disconnected'));
    }

    if (forCall) {
      _callSocket?.disconnect();
      _callSocket = socket;
    } else {
      _messageSocket?.disconnect();
      _messageSocket = socket;
    }

    socket.connect();
    return connectedCompleter.future;
  }

  void _flushPendingMessages() {
    if (_messageSocket == null || !_messageConnected) return;
    for (final payload in List.of(_pendingMessages)) {
      _messageSocket!.emit('message:send', payload);
    }
    _pendingMessages.clear();
  }

  void sendMessage(Map<String, dynamic> payload, [void Function(dynamic)? ack]) {
    if (_messageSocket != null && _messageConnected) {
      if (ack != null) {
        _messageSocket!.emitWithAck('message:send', payload, ack: ack);
      } else {
        _messageSocket!.emit('message:send', payload);
      }
    } else {
      _pendingMessages.add(payload);
      ack?.call({'status': 'queued'});
    }
  }

  void joinConversation(String conversationId) {
    if (_messageSocket == null) return;
    _messageSocket!.emit('conversation:join', {'conversation': conversationId});
  }

  void leaveConversation(String conversationId) {
    if (_messageSocket == null) return;
    _messageSocket!.emit('conversation:leave', {'conversation': conversationId});
  }

  void sendTyping(String conversationId) {
    if (_messageSocket == null) return;
    _messageSocket!.emit('typing', {'conversation': conversationId});
  }

  void sendStopTyping(String conversationId) {
    if (_messageSocket == null) return;
    _messageSocket!.emit('stopTyping', {'conversation': conversationId});
  }

  void sendCallEvent(Map<String, dynamic> payload) {
    if (_callSocket == null) return;
    _callSocket!.emit(payload['type'], payload);
  }

  void disconnect({bool forCall = false}) {
    if (forCall) {
      _callSocket?.disconnect();
      _callConnected = false;
    } else {
      _messageSocket?.disconnect();
      _messageConnected = false;
    }
  }

  void dispose() {
    _messageSocket?.disconnect();
    _callSocket?.disconnect();
    // Do not close broadcast controllers here. Closing them prevents
    // future consumers from subscribing after a transient dispose.
    // Only disconnect sockets; controllers remain open for the app lifetime.
  }

  /// Fully shutdown the service and close internal stream controllers.
  /// Call this only when the app is terminating.
  void shutdown() {
    _messageSocket?.disconnect();
    _callSocket?.disconnect();
    if (!_messageController.isClosed) {
      _messageController.close();
    }
    if (!_presenceController.isClosed) {
      _presenceController.close();
    }
    if (!_readReceiptController.isClosed) {
      _readReceiptController.close();
    }
    if (!_callController.isClosed) {
      _callController.close();
    }
  }
}
