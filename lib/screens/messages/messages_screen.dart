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
import '../../services/api_service.dart';
import '../../services/call_service.dart';
import '../../services/websocket_service.dart';
import '../../widgets/messages/application_sent_card.dart';
import '../../widgets/messages/chat_bubble.dart';
import '../../widgets/messages/conversation_list.dart';
import '../../widgets/messages/hire_request_card.dart';
import '../../widgets/messages/new_message_search_dialog.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/common/glass_container.dart';

const _kBackground = Color(0xFF0D0C14);
const _kPanel = Color(0xFF16151F);
const _kBorder = Color(0xFF292636);
const _kAccentStart = Color(0xFF6C5DD3);
const _kAccentEnd = Color(0xFF8D80FF);

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, this.showAppNavigation = true});

  final bool showAppNavigation;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final ConversationProvider _provider;
  late CallService _callService;
  bool _callServiceReady = false;
  final TextEditingController _composerController = TextEditingController();
  bool _composerHasText = false;

  @override
  void initState() {
    super.initState();
    _provider = ConversationProvider();
    _provider.loadConversations();
    _setupCallService();
    _composerController.addListener(() {
      final hasText = _composerController.text.trim().isNotEmpty;
      if (hasText != _composerHasText) {
        setState(() => _composerHasText = hasText);
      }
    });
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
      _showGlassSnackBar('Unable to start the call. Please try again.');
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

  void _showGlassSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _kPanel.withOpacity(0.95),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void _sendMessage() {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    _provider.sendMessage(text);
    _composerController.clear();
  }

  Future<void> _openNewMessageDialog() async {
    if (!mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'New message',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, anim, secondaryAnim) {
        return NewMessageSearchDialog(
          onUserSelected: _handleNewMessageUserSelected,
        );
      },
      transitionBuilder: (context, anim, secondaryAnim, child) {
        return FadeTransition(opacity: anim, child: child);
      },
    );
  }

  Future<void> _handleNewMessageUserSelected(Map<String, dynamic> user) async {
    final otherUserId = user['id']?.toString() ?? user['_id']?.toString() ?? '';
    if (otherUserId.isEmpty) return;

    try {
      final conversation = await ApiService.findOrCreateConversation(
        otherUserId,
      );
      final conversationId = conversation['id']?.toString() ?? '';
      if (conversationId.isEmpty) {
        throw Exception('Conversation id missing.');
      }

      final conversationSummary = _provider.conversationSummaryFromUser(
        user,
        conversationData: conversation,
      );
      _provider.upsertConversation(conversationSummary);
      _provider.selectConversation(conversationId);
    } catch (_) {
      if (!mounted) return;
      _showGlassSnackBar('Unable to start a conversation. Please try again.');
    }
  }

  void _handleNavSelection(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case AppNavItem.nearby:
        Navigator.of(context).pushReplacementNamed('/nearby');
        break;
      case AppNavItem.post:
        Navigator.of(context).pushReplacementNamed('/post');
        break;
      case AppNavItem.messages:
        break;
      case AppNavItem.profile:
        Navigator.of(context).pushReplacementNamed('/profile');
        break;
    }
  }

  void _openProfile() {
    Navigator.of(context).pushReplacementNamed('/profile');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        return Scaffold(
          backgroundColor: _kBackground,
          bottomNavigationBar: compact && widget.showAppNavigation
              ? AppNavigation(
                  activeItem: AppNavItem.messages,
                  useBottomNav: true,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                )
              : null,
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.9, -1),
                radius: 1.4,
                colors: [Color(0xFF211D3A), _kBackground],
                stops: [0, 0.6],
              ),
            ),
            child: SafeArea(
              child: AnimatedBuilder(
                animation: _provider,
                builder: (context, _) {
                  final selectedConversation = _provider.selectedConversation;
                  if (compact) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: selectedConversation == null
                          ? SizedBox(
                              key: const ValueKey('list'),
                              width: constraints.maxWidth,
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
                                onCreateConversationTapped:
                                    _openNewMessageDialog,
                              ),
                            )
                          : KeyedSubtree(
                              key: const ValueKey('chat'),
                              child: _buildMobileChatView(selectedConversation),
                            ),
                    );
                  }

                  return Row(
                    children: [
                      if (widget.showAppNavigation)
                        AppNavigation(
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
                                onCreateConversationTapped:
                                    _openNewMessageDialog,
                              ),
                            ),
                            Container(
                              width: 1,
                              color: _kBorder.withOpacity(0.6),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 240),
                                  child: selectedConversation == null
                                      ? Center(
                                          key: const ValueKey('placeholder'),
                                          child: FadeSlideIn(
                                            child: Text(
                                              'Select a conversation to begin',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.5,
                                                ),
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Column(
                                          key: ValueKey(
                                            selectedConversation.id,
                                          ),
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            _buildHeader(selectedConversation),
                                            const SizedBox(height: 14),
                                            if (selectedConversation
                                                .hireRequests
                                                .isNotEmpty)
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: SizedBox(
                                                  width: 320,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .stretch,
                                                    children: selectedConversation
                                                        .hireRequests
                                                        .map(
                                                          (request) => Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  bottom: 12.0,
                                                                ),
                                                            child:
                                                                HireRequestCard(
                                                                  request:
                                                                      request,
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
                                              child: GlassContainer(
                                                borderRadius: 20,
                                                padding: const EdgeInsets.all(
                                                  16,
                                                ),
                                                child:
                                                    _provider.isLoadingMessages
                                                    ? const Center(
                                                        child:
                                                            CircularProgressIndicator(
                                                              color:
                                                                  _kAccentEnd,
                                                            ),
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
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ConversationSummary conversation) {
    final isSmallPhone = MediaQuery.of(context).size.width < 360;

    return GlassContainer(
      borderRadius: 18,
      padding: EdgeInsets.symmetric(
        horizontal: isSmallPhone ? 12 : 16,
        vertical: 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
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
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmallPhone ? 17 : 19,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  conversation.presenceText,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: isSmallPhone ? 12 : 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _buildHeaderAction(
            icon: TablerIcons.phone,
            onTap: () => _launchCall(CallType.voice),
          ),
          const SizedBox(width: 8),
          _buildHeaderAction(
            icon: TablerIcons.video,
            onTap: () => _launchCall(CallType.video),
          ),
          const SizedBox(width: 8),
          _buildHeaderAction(icon: TablerIcons.dots, onTap: () {}),
        ],
      ),
    );
  }

  Widget _buildHeaderAction({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return _TapScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Icon(icon, color: Colors.white70, size: 18),
      ),
    );
  }

  Widget _buildMessageThread(ConversationSummary conversation) {
    final messages = _provider.messagesForConversation(conversation.id);
    if (messages.isEmpty) {
      return Center(
        child: FadeSlideIn(
          child: Text(
            'No messages yet. Send the first message to start the conversation.',
            style: TextStyle(color: Colors.white.withOpacity(0.5)),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: messages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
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
              _TapScale(
                onTap: _provider.clearSelectedConversation,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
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
        const SizedBox(height: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                  child: GlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(14),
                    child: _provider.isLoadingMessages
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: _kAccentEnd,
                            ),
                          )
                        : _buildMessageThread(conversation),
                  ),
                ),
                const SizedBox(height: 10),
                _buildComposer(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComposer() {
    final isSmallPhone = MediaQuery.of(context).size.width < 360;

    return GlassContainer(
      borderRadius: 20,
      padding: EdgeInsets.symmetric(
        horizontal: isSmallPhone ? 10 : 14,
        vertical: 8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              TablerIcons.paperclip,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
          if (!isSmallPhone)
            IconButton(
              onPressed: () {},
              icon: Icon(
                TablerIcons.photo,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          Expanded(
            child: TextField(
              controller: _composerController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Write a message…',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
                border: InputBorder.none,
              ),
              minLines: 1,
              maxLines: 4,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          if (!isSmallPhone)
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.emoji_emotions_outlined,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          const SizedBox(width: 4),
          _TapScale(
            onTap: _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: _composerHasText
                      ? const [_kAccentStart, _kAccentEnd]
                      : [
                          Colors.white.withOpacity(0.08),
                          Colors.white.withOpacity(0.08),
                        ],
                ),
                boxShadow: _composerHasText
                    ? [
                        BoxShadow(
                          color: _kAccentStart.withOpacity(0.45),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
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

/// Tiny reusable press-scale wrapper for icon buttons so every tappable
/// affordance in the screen has a consistent, lightweight animation.
class _TapScale extends StatefulWidget {
  const _TapScale({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<_TapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 110),
        child: widget.child,
      ),
    );
  }
}
