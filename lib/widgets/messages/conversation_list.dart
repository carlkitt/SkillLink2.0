import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../providers/conversation_provider.dart';
import '../common/glass_container.dart';

class ConversationList extends StatelessWidget {
  final List<ConversationSummary> conversations;
  final String? selectedConversationId;
  final String searchQuery;
  final ConversationFilter activeFilter;
  final bool isLoading;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ConversationFilter> onFilterChanged;
  final ValueChanged<String> onConversationSelected;
  final VoidCallback onCreateConversationTapped;

  const ConversationList({
    Key? key,
    required this.conversations,
    required this.selectedConversationId,
    required this.searchQuery,
    required this.activeFilter,
    required this.isLoading,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onConversationSelected,
    required this.onCreateConversationTapped,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmallPhone = width < 360;
    final horizontalPad = isSmallPhone ? 14.0 : 20.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalPad, 22, horizontalPad, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Messages',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSmallPhone ? 21 : 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  if (conversations.isNotEmpty)
                    Text(
                      '${conversations.length}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _SearchField(
                      value: searchQuery,
                      onChanged: onSearchChanged,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _NewMessageButton(onTap: onCreateConversationTapped),
                ],
              ),
              const SizedBox(height: 14),
              _buildFilterTabs(),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: isLoading
                ? const Center(
                    key: ValueKey('loading'),
                    child: CircularProgressIndicator(color: Color(0xFF8D80FF)),
                  )
                : conversations.isEmpty
                ? _EmptyState(key: const ValueKey('empty'), query: searchQuery)
                : ListView.separated(
                    key: const ValueKey('list'),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallPhone ? 8 : 12,
                    ).copyWith(bottom: 16),
                    itemCount: conversations.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final conversation = conversations[index];
                      final isSelected =
                          conversation.id == selectedConversationId;
                      return FadeSlideIn(
                        delay: Duration(milliseconds: index * 25),
                        child: _ConversationTile(
                          conversation: conversation,
                          isSelected: isSelected,
                          isSmallPhone: isSmallPhone,
                          onTap: () => onConversationSelected(conversation.id),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    final filters = ConversationFilter.values;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final selected = filter == activeFilter;
          return GestureDetector(
            onTap: () => onFilterChanged(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: selected
                    ? const LinearGradient(
                        colors: [Color(0xFF6C5DD3), Color(0xFF8D80FF)],
                      )
                    : null,
                color: selected ? null : Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : Colors.white.withOpacity(0.10),
                ),
              ),
              child: Center(
                child: Text(
                  filter.label,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 16,
      blur: 10,
      padding: EdgeInsets.zero,
      color: Colors.white.withOpacity(0.05),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search conversations…',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
          prefixIcon: const Icon(
            TablerIcons.search,
            color: Colors.white54,
            size: 19,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class _NewMessageButton extends StatefulWidget {
  const _NewMessageButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_NewMessageButton> createState() => _NewMessageButtonState();
}

class _NewMessageButtonState extends State<_NewMessageButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              colors: [Color(0xFF6C5DD3), Color(0xFF8D80FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C5DD3).withOpacity(0.4),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(TablerIcons.pencil, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.isSelected,
    required this.isSmallPhone,
    required this.onTap,
  });

  final ConversationSummary conversation;
  final bool isSelected;
  final bool isSmallPhone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 18,
      blur: isSelected ? 16 : 0,
      selected: isSelected,
      color: isSelected
          ? const Color(0xFF6C5DD3).withOpacity(0.22)
          : Colors.white.withOpacity(0.035),
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: isSmallPhone ? 20 : 22,
            backgroundImage: NetworkImage(conversation.avatarUrl),
            backgroundColor: Colors.grey.shade800,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        conversation.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: isSmallPhone ? 14 : 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      conversation.latestMessageTime,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  conversation.latestMessagePreview,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: isSmallPhone ? 12 : 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('empty-state'),
      child: FadeSlideIn(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                color: Colors.white.withOpacity(0.25),
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                query.isEmpty
                    ? 'No conversations yet'
                    : 'No matches for "$query"',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
