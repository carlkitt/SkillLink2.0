import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../providers/conversation_provider.dart';
import '../../screens/call/call_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../providers/auth_provider.dart';
import '../../services/call_service.dart';
import '../../services/websocket_service.dart';
import '../../widgets/messages/application_sent_card.dart';
import '../../widgets/messages/chat_bubble.dart';
import '../../widgets/messages/conversation_list.dart';
import '../../widgets/messages/hire_request_card.dart';
import '../../widgets/navigation/app_nav_rail.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final ConversationProvider _provider;
  late CallService _callService;
  bool _callServiceReady = false;
  final TextEditingController _composerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _provider = ConversationProvider();
    _provider.loadConversations();
    _setupCallService();
  }

  @override
  void dispose() {
    _composerController.dispose();
    _provider.dispose();
    if (_callServiceReady) {
      unawaited(_callService.dispose());
    }
    super.dispose();
  }

  Future<void> _setupCallService() async {
    if (_callServiceReady) {
      await _callService.dispose();
    }

    _callService = CallService(signalingService: WebSocketService());
    _callServiceReady = true;
    await _callService.init();
    _callService.onEnded = () {};
    _callService.onCancelled = () {};
    _callService.onRejected = () {};
    _callService.onIncoming = (payload) {};
    _callService.onIceCandidate = (_) {};
    _callService.onStateChanged = (_) {};
  }

  Future<void> _launchCall(CallType type) async {
    final selectedConversation = _provider.selectedConversation;
    if (selectedConversation == null) return;

    try {
      await _callService.startCall(selectedConversation.id, type);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to start the call. Please try again.'),
        ),
      );
      await _setupCallService();
      return;
    }

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CallScreen(
          conversation: selectedConversation,
          callType: type,
          callService: _callService,
        ),
      ),
    );
    if (!mounted) return;

    await _setupCallService();
  }

  void _sendMessage() {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    _provider.sendMessage(text);
    _composerController.clear();
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        break;
      case AppNavItem.nearby:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const NearbyScreen()),
        );
        break;
      case AppNavItem.post:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
        );
        break;
      case AppNavItem.messages:
        break;
      case AppNavItem.profile:
        final userId = AuthProvider.userId ?? '';
        if (userId.isNotEmpty) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
          );
        }
        break;
    }
  }

  void _openProfile() {
    final userId = AuthProvider.userId ?? '';
    if (userId.isNotEmpty) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0C14),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _provider,
          builder: (context, _) {
            final selectedConversation = _provider.selectedConversation;
            return LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 1000;
                final isWide = constraints.maxWidth >= 1100;
                if (!isWide) {
                  return selectedConversation == null
                      ? Container(
                          width: constraints.maxWidth,
                          color: const Color(0xFF16151F),
                          child: ConversationList(
                            conversations: _provider.filteredConversations,
                            selectedConversationId:
                                _provider.selectedConversationId,
                            searchQuery: _provider.searchQuery,
                            activeFilter: _provider.activeFilter,
                            isLoading: _provider.isLoadingConversations,
                            onSearchChanged: _provider.updateSearchQuery,
                            onFilterChanged: _provider.updateFilter,
                            onConversationSelected:
                                _provider.selectConversation,
                          ),
                        )
                      : _buildMobileChatView(selectedConversation);
                }

                return Row(
                  children: [
                    AppNavRail(
                      activeItem: AppNavItem.messages,
                      compact: compact,
                      onItemSelected: _handleNavSelection,
                      onViewProfile: _openProfile,
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 380,
                            child: Container(
                              color: const Color(0xFF16151F),
                              child: ConversationList(
                                conversations: _provider.filteredConversations,
                                selectedConversationId:
                                    _provider.selectedConversationId,
                                searchQuery: _provider.searchQuery,
                                activeFilter: _provider.activeFilter,
                                isLoading: _provider.isLoadingConversations,
                                onSearchChanged: _provider.updateSearchQuery,
                                onFilterChanged: _provider.updateFilter,
                                onConversationSelected:
                                    _provider.selectConversation,
                              ),
                            ),
                          ),
                          const VerticalDivider(
                            width: 1,
                            color: Color(0xFF292636),
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              color: const Color(0xFF0D0C14),
                              child: selectedConversation == null
                                  ? const Center(
                                      child: Text(
                                        'Select a conversation to begin',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 16,
                                        ),
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _buildHeader(selectedConversation),
                                        const SizedBox(height: 14),
                                        if (selectedConversation
                                            .hireRequests
                                            .isNotEmpty)
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: SizedBox(
                                              width: 320,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                children: selectedConversation
                                                    .hireRequests
                                                    .map(
                                                      (request) => Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              bottom: 12.0,
                                                            ),
                                                        child: HireRequestCard(
                                                          request: request,
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                            ),
                                          ),
                                        if (selectedConversation
                                                .applicationRequest !=
                                            null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 16,
                                            ),
                                            child: ApplicationSentCard(
                                              request: selectedConversation
                                                  .applicationRequest!,
                                            ),
                                          ),
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF16151F),
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                            padding: const EdgeInsets.all(16),
                                            child: _provider.isLoadingMessages
                                                ? const Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  )
                                                : _buildMessageThread(
                                                    selectedConversation,
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        _buildComposer(),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(ConversationSummary conversation) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 26,
          backgroundImage: NetworkImage(conversation.avatarUrl),
          backgroundColor: Colors.grey.shade800,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                conversation.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                conversation.presenceText,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _buildHeaderAction(
          icon: TablerIcons.phone,
          label: 'Voice',
          onTap: () => _launchCall(CallType.voice),
        ),
        const SizedBox(width: 10),
        _buildHeaderAction(
          icon: TablerIcons.video,
          label: 'Video',
          onTap: () => _launchCall(CallType.video),
        ),
        const SizedBox(width: 10),
        _buildHeaderAction(icon: TablerIcons.dots, label: 'More', onTap: () {}),
      ],
    );
  }

  Widget _buildHeaderAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E1D2A),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white70, size: 18),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageThread(ConversationSummary conversation) {
    final messages = _provider.messagesForConversation(conversation.id);
    if (messages.isEmpty) {
      return const Center(
        child: Text(
          'No messages yet. Send the first message to start the conversation.',
          style: TextStyle(color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      itemCount: messages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => ChatBubble(message: messages[index]),
    );
  }

  Widget _buildMobileChatView(ConversationSummary conversation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _provider.selectedConversationId = null,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1D2A),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: const Icon(
                    TablerIcons.arrow_left,
                    color: Colors.white70,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _buildHeader(conversation)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: Container(
            color: const Color(0xFF0D0C14),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (conversation.hireRequests.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: conversation.hireRequests
                        .map(
                          (request) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: HireRequestCard(request: request),
                          ),
                        )
                        .toList(),
                  ),
                if (conversation.applicationRequest != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ApplicationSentCard(
                      request: conversation.applicationRequest!,
                    ),
                  ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF16151F),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: _provider.isLoadingMessages
                        ? const Center(child: CircularProgressIndicator())
                        : _buildMessageThread(conversation),
                  ),
                ),
                const SizedBox(height: 12),
                _buildComposer(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComposer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16151F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF292636)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(TablerIcons.paperclip, color: Colors.white70),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(TablerIcons.photo, color: Colors.white70),
          ),
          Expanded(
            child: TextField(
              controller: _composerController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Write a message…',
                hintStyle: TextStyle(color: Colors.white38),
                border: InputBorder.none,
              ),
              minLines: 1,
              maxLines: 4,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.emoji_emotions, color: Colors.white70),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF534AB7),
              ),
              padding: const EdgeInsets.all(12),
              child: const Icon(
                TablerIcons.arrow_right,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
