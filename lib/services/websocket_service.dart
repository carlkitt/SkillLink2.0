import 'dart:async';

class WebSocketService {
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _presenceController =
      StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _readReceiptController =
      StreamController.broadcast();
  final StreamController<Map<String, dynamic>> _callController =
      StreamController.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  Stream<Map<String, dynamic>> get presenceUpdates =>
      _presenceController.stream;
  Stream<Map<String, dynamic>> get readReceipts =>
      _readReceiptController.stream;
  Stream<Map<String, dynamic>> get callEvents => _callController.stream;

  void connect(String token) {
    // Placeholder: socket infrastructure will be completed once backend event contracts exist.
  }

  void disconnect() {
    // Placeholder.
  }

  void sendMessage(Map<String, dynamic> payload) {
    // Placeholder: integrate with backend websocket once available.
  }

  void sendCallEvent(Map<String, dynamic> payload) {
    // Placeholder: send signaling events through the signaling socket only.
  }

  void dispose() {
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
