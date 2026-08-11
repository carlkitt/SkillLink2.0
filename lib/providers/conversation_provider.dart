import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../constants.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';
import '../utils/formatters.dart';

enum ConversationFilter { all, unread, groups, archived }

extension ConversationFilterLabel on ConversationFilter {
  String get label {
    switch (this) {
      case ConversationFilter.all:
        return 'All';
      case ConversationFilter.unread:
        return 'Unread';
      case ConversationFilter.groups:
        return 'Groups';
      case ConversationFilter.archived:
        return 'Archived';
    }
  }
}

enum MessageStatus { sending, failed, sent, delivered, read }

extension MessageStatusLabel on MessageStatus {
  String get label {
    switch (this) {
      case MessageStatus.sending:
        return 'Sending';
      case MessageStatus.failed:
        return 'Failed';
      case MessageStatus.sent:
        return 'Sent';
      case MessageStatus.delivered:
        return 'Delivered';
      case MessageStatus.read:
        return 'Read';
    }
  }
}

class MessageItem {
  final String id;
  final String text;
  final String timestamp;
  final bool isOutgoing;
  final MessageStatus status;
  final List<String> mediaUrls;

  MessageItem({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isOutgoing,
    required this.status,
    this.mediaUrls = const [],
  });

  MessageItem copyWith({
    String? id,
    String? text,
    String? timestamp,
    bool? isOutgoing,
    MessageStatus? status,
    List<String>? mediaUrls,
  }) {
    return MessageItem(
      id: id ?? this.id,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isOutgoing: isOutgoing ?? this.isOutgoing,
      status: status ?? this.status,
      mediaUrls: mediaUrls ?? this.mediaUrls,
    );
  }
}

class RequestCardItem {
  final String id;
  final String recipientName;
  final String status;
  final String skillTag;
  final String description;
  final String postId;

  RequestCardItem({
    required this.id,
    required this.recipientName,
    required this.status,
    required this.skillTag,
    required this.description,
    this.postId = '',
  });
}

class ConversationSummary {
  final String id;
  final String name;
  final String username;
  final String avatarUrl;
  final String latestMessagePreview;
  final String latestMessageTime;
  final bool isGroup;
  final bool isArchived;
  final bool hasUnread;
  String presenceText;
  final List<RequestCardItem> hireRequests;
  final RequestCardItem? applicationRequest;

  ConversationSummary({
    required this.id,
    required this.name,
    required this.username,
    required this.avatarUrl,
    required this.latestMessagePreview,
    required this.latestMessageTime,
    required this.isGroup,
    required this.isArchived,
    required this.hasUnread,
    required this.presenceText,
    this.hireRequests = const [],
    this.applicationRequest,
  });
}

class ConversationProvider extends ChangeNotifier {
  final WebSocketService _socketService = WebSocketService();
  final List<StreamSubscription> _subscriptions = [];
  final List<ConversationSummary> _conversations = [];
  final Map<String, List<MessageItem>> _messages = {};

  bool isLoadingConversations = false;
  bool isLoadingMessages = false;
  String? selectedConversationId;
  String searchQuery = '';
  ConversationFilter activeFilter = ConversationFilter.all;

  List<ConversationSummary> get filteredConversations {
    var items = [..._conversations];
    if (activeFilter == ConversationFilter.unread) {
      items = items.where((item) => item.hasUnread).toList();
    } else if (activeFilter == ConversationFilter.groups) {
      items = items.where((item) => item.isGroup).toList();
    } else if (activeFilter == ConversationFilter.archived) {
      items = items.where((item) => item.isArchived).toList();
    }
    if (searchQuery.isNotEmpty) {
      final lowerQuery = searchQuery.toLowerCase();
      items = items
          .where(
            (item) =>
                item.name.toLowerCase().contains(lowerQuery) ||
                item.username.toLowerCase().contains(lowerQuery) ||
                item.latestMessagePreview.toLowerCase().contains(lowerQuery),
          )
          .toList();
    }
    return items;
  }

  ConversationSummary? get selectedConversation {
    if (selectedConversationId == null) return null;
    try {
      return _conversations.firstWhere(
        (conversation) => conversation.id == selectedConversationId,
      );
    } catch (_) {
      return null;
    }
  }

  List<MessageItem> messagesForConversation(String conversationId) {
    return _messages[conversationId] ?? [];
  }

  void upsertConversation(ConversationSummary conversation) {
    final index = _conversations.indexWhere(
      (item) => item.id == conversation.id,
    );
    if (index >= 0) {
      _conversations[index] = conversation;
    } else {
      _conversations.insert(0, conversation);
    }
    notifyListeners();
  }

  ConversationSummary conversationSummaryFromUser(
    Map<String, dynamic> user, {
    Map<String, dynamic>? conversationData,
  }) {
    final name = user['name']?.toString() ?? 'Unknown';
    final username = user['username']?.toString() ?? '';
    final avatarUrl =
        user['avatarUrl']?.toString() ??
        'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=534AB7&color=ffffff';
    final latestMessagePreview = conversationData?['lastMessage'] != null
        ? conversationData!['lastMessage']['text']?.toString() ?? ''
        : '';
    final latestMessageTime = formatMessageTimestamp(
      conversationData?['lastMessage'] != null
          ? conversationData!['lastMessage']['createdAt']?.toString() ??
                conversationData['updatedAt']?.toString() ??
                DateTime.now().toIso8601String()
          : conversationData?['updatedAt']?.toString() ??
                DateTime.now().toIso8601String(),
    );

    return ConversationSummary(
      id:
          conversationData?['id']?.toString() ??
          conversationData?['_id']?.toString() ??
          user['id']?.toString() ??
          user['_id']?.toString() ??
          '',
      name: name,
      username: username,
      avatarUrl: avatarUrl,
      latestMessagePreview: latestMessagePreview,
      latestMessageTime: latestMessageTime,
      isGroup: false,
      isArchived: conversationData?['isArchived'] as bool? ?? false,
      hasUnread: (conversationData?['unreadCount'] as int? ?? 0) > 0,
      presenceText: 'Active now',
      hireRequests: const [],
      applicationRequest: null,
    );
  }

  void loadConversations() async {
    isLoadingConversations = true;
    notifyListeners();

    try {
      final data = await ApiService.fetchConversations();
      _conversations.clear();
      _conversations.addAll(data.map((item) => _conversationFromJson(item)));
      if (_conversations.isNotEmpty) {
        selectConversation(_conversations.first.id);
      }
    } catch (_) {
      _conversations.clear();
    }

    isLoadingConversations = false;
    notifyListeners();
  }

  void selectConversation(String conversationId) {
    if (selectedConversationId != null &&
        selectedConversationId != conversationId) {
      _socketService.leaveConversation(selectedConversationId!);
    }
    selectedConversationId = conversationId;
    notifyListeners();
    loadMessages(conversationId);
  }

  /// Clears the current selection (used by the mobile back button) and
  /// leaves the socket room for the previously selected conversation.
  /// Unlike assigning `selectedConversationId` directly, this notifies
  /// listeners so the UI actually rebuilds back to the conversation list.
  void clearSelectedConversation() {
    if (selectedConversationId != null) {
      _socketService.leaveConversation(selectedConversationId!);
    }
    selectedConversationId = null;
    notifyListeners();
  }

  void loadMessages(String conversationId) async {
    isLoadingMessages = true;
    notifyListeners();

    try {
      final data = await ApiService.fetchConversationMessages(conversationId);
      _messages[conversationId] = data
          .map((item) => _messageFromJson(item))
          .toList();
      _cleanupSocketSubscriptions();
      if (!_socketService.isMessageConnected) {
        await _socketService.connect(
          AppConfig.backendBaseUrl,
          namespace: '/messaging',
        );
      }
      _socketService.joinConversation(conversationId);
      _subscriptions.add(
        _socketService.messages.listen(_onIncomingSocketMessage),
      );
      _subscriptions.add(
        _socketService.presenceUpdates.listen(_onPresenceUpdate),
      );
      _subscriptions.add(_socketService.readReceipts.listen(_onReadReceipt));
    } catch (_) {
      _messages[conversationId] = [];
    }

    isLoadingMessages = false;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void updateFilter(ConversationFilter filter) {
    activeFilter = filter;
    notifyListeners();
  }

  void sendMessage(String text) {
    final conversationId = selectedConversationId;
    if (conversationId == null) return;

    final message = MessageItem(
      id: _randomId(),
      text: text,
      timestamp: _clockTime(),
      isOutgoing: true,
      status: MessageStatus.sending,
    );

    _messages.putIfAbsent(conversationId, () => []).add(message);
    notifyListeners();

    _socketService.sendMessage(
      {'conversation': conversationId, 'text': text, 'tempId': message.id},
      (response) {
        if (response is Map<String, dynamic>) {
          if (response['status'] == 'ok') {
            _updateMessageStatus(
              conversationId,
              message.id,
              MessageStatus.sent,
            );
          } else {
            _updateMessageStatus(
              conversationId,
              message.id,
              MessageStatus.failed,
            );
          }
        }
      },
    );
  }

  void _onIncomingSocketMessage(Map<String, dynamic> data) {
    final conversationId = data['conversation'] as String?;
    if (conversationId == null) return;

    final eventName = data['_event'] as String?;
    final message = _messageFromJson(data);
    final messages = _messages.putIfAbsent(conversationId, () => []);
    final tempId = data['tempId'] as String?;

    if (tempId != null) {
      final index = messages.indexWhere((item) => item.id == tempId);
      if (index >= 0) {
        messages[index] = messages[index].copyWith(
          id: message.id,
          status: message.status,
          text: message.text,
          mediaUrls: message.mediaUrls,
        );
        notifyListeners();
        return;
      }
    }

    final existingIndex = messages.indexWhere((item) => item.id == message.id);
    if (existingIndex >= 0) {
      if (eventName == 'message:delivered' || eventName == 'messageDelivered') {
        _updateMessageStatus(
          conversationId,
          message.id,
          MessageStatus.delivered,
        );
      }
      return;
    }

    if (eventName == 'message:delivered' || eventName == 'messageDelivered') {
      _updateMessageStatus(conversationId, message.id, MessageStatus.delivered);
      return;
    }

    messages.add(message);
    notifyListeners();
  }

  void _onPresenceUpdate(Map<String, dynamic> data) {
    final conversationId = data['conversationId'] as String?;
    final presenceText = data['presenceText'] as String?;
    if (conversationId == null || presenceText == null) return;

    try {
      final conversation = _conversations.firstWhere(
        (item) => item.id == conversationId,
      );
      conversation.presenceText = presenceText;
      notifyListeners();
    } catch (_) {
      // ignore missing conversation
    }
  }

  void _onReadReceipt(Map<String, dynamic> data) {
    final conversationId = data['conversation'] as String?;
    final messageId = data['messageId'] as String?;
    if (conversationId == null) return;

    if (messageId != null) {
      _updateMessageStatus(conversationId, messageId, MessageStatus.read);
      return;
    }

    final messages = _messages[conversationId];
    if (messages == null) return;

    for (var i = 0; i < messages.length; i++) {
      final current = messages[i];
      if (current.isOutgoing && current.status != MessageStatus.read) {
        messages[i] = current.copyWith(status: MessageStatus.read);
      }
    }
    notifyListeners();
  }

  void _updateMessageStatus(
    String conversationId,
    String messageId,
    MessageStatus status,
  ) {
    final messages = _messages[conversationId];
    if (messages == null) return;
    final index = messages.indexWhere((message) => message.id == messageId);
    if (index < 0) return;

    final current = messages[index];
    if (status.index <= current.status.index) return;

    messages[index] = current.copyWith(status: status);
    notifyListeners();
  }

  void _cleanupSocketSubscriptions() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  ConversationSummary _conversationFromJson(Map<String, dynamic> json) {
    return ConversationSummary(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown',
      username: json['username']?.toString() ?? '',
      avatarUrl:
          json['avatarUrl']?.toString() ??
          'https://ui-avatars.com/api/?name=${Uri.encodeComponent(json['name']?.toString() ?? 'Unknown')}&background=534AB7&color=ffffff',
      latestMessagePreview: json['latestMessagePreview']?.toString() ?? '',
      latestMessageTime: formatMessageTimestamp(
        json['latestMessageTime']?.toString() ?? '',
      ),
      isGroup: json['isGroup'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
      hasUnread: json['hasUnread'] as bool? ?? false,
      presenceText: json['presenceText']?.toString() ?? 'Active now',
      hireRequests:
          (json['hireRequests'] as List<dynamic>?)
              ?.map(
                (item) =>
                    _requestFromJson(Map<String, dynamic>.from(item as Map)),
              )
              .toList() ??
          [],
      applicationRequest: json['applicationRequest'] != null
          ? _requestFromJson(
              Map<String, dynamic>.from(json['applicationRequest'] as Map),
            )
          : null,
    );
  }

  RequestCardItem _requestFromJson(Map<String, dynamic> json) {
    return RequestCardItem(
      id: json['id']?.toString() ?? '',
      recipientName: json['recipientName']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      skillTag: json['skillTag']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      postId: json['postId']?.toString() ?? json['post_id']?.toString() ?? '',
    );
  }

  MessageItem _messageFromJson(Map<String, dynamic> json) {
    final sender = json['sender'];
    String senderId = '';
    if (sender is Map<String, dynamic>) {
      senderId = sender['id']?.toString() ?? sender['_id']?.toString() ?? '';
    } else if (sender is String) {
      senderId = sender;
    }

    final timestamp =
        json['timestamp']?.toString() ?? json['createdAt']?.toString();
    final formattedTimestamp = formatMessageTimestamp(timestamp);
    final statusString = json['status']?.toString() ?? 'sent';

    MessageStatus status;
    switch (statusString) {
      case 'sending':
        status = MessageStatus.sending;
        break;
      case 'delivered':
        status = MessageStatus.delivered;
        break;
      case 'read':
        status = MessageStatus.read;
        break;
      case 'failed':
        status = MessageStatus.failed;
        break;
      default:
        status = MessageStatus.sent;
    }

    return MessageItem(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? _randomId(),
      text: json['text']?.toString() ?? '',
      timestamp: formattedTimestamp.isNotEmpty
          ? formattedTimestamp
          : _clockTime(),
      isOutgoing: senderId.isNotEmpty && senderId == AuthProvider.userId,
      status: status,
      mediaUrls:
          (json['mediaUrls'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          (json['attachments'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          [],
    );
  }

  String _randomId() => List<int>.generate(
    16,
    (_) => Random().nextInt(256),
  ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  String _clockTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _cleanupSocketSubscriptions();
    _socketService.dispose();
    super.dispose();
  }
}
