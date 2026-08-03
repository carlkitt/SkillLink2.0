import 'dart:async';

class WebSocketService {
  final StreamController<Map<String, dynamic>> _messageController = StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _presenceController = StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _readReceiptController = StreamController.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  Stream<Map<String, dynamic>> get presenceUpdates => _presenceController.stream;
  Stream<Map<String, dynamic>> get readReceipts => _readReceiptController.stream;

  void connect(String token) {
    // Placeholder: socket infrastructure will be completed once backend event contracts exist.
  }

  void disconnect() {
    // Placeholder.
  }

  void sendMessage(Map<String, dynamic> payload) {
    // Placeholder: integrate with backend websocket once available.
  }

  void dispose() {
    _messageController.close();
    _presenceController.close();
    _readReceiptController.close();
  }
}

