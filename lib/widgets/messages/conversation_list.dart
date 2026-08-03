import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../providers/conversation_provider.dart';

class ConversationList extends StatelessWidget {
  final List<ConversationSummary> conversations;
  final String? selectedConversationId;
  final String searchQuery;
  final ConversationFilter activeFilter;
  final bool isLoading;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ConversationFilter> onFilterChanged;
  final ValueChanged<String> onConversationSelected;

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
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Messages', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _buildSearchField(context),
              const SizedBox(height: 16),
              _buildFilterTabs(context),
            ],
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: conversations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final conversation = conversations[index];
                    final isSelected = conversation.id == selectedConversationId;
                    return GestureDetector(
                      onTap: () => onConversationSelected(conversation.id),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF534AB7) : const Color(0xFF1E1D2A),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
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
                                            fontSize: 15,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        conversation.latestMessageTime,
                                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    conversation.latestMessagePreview,
                                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1D2A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        onChanged: onSearchChanged,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search conversations…',
          hintStyle: const TextStyle(color: Colors.white38),
          prefixIcon: const Icon(TablerIcons.search, color: Colors.white54),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterTabs(BuildContext context) {
    final filters = ConversationFilter.values;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filters
          .map((filter) => ChoiceChip(
                label: Text(filter.label),
                selected: filter == activeFilter,
                onSelected: (_) => onFilterChanged(filter),
                selectedColor: const Color(0xFF534AB7),
                backgroundColor: const Color(0xFF1E1D2A),
                labelStyle: TextStyle(
                  color: filter == activeFilter ? Colors.white : Colors.white70,
                ),
              ))
          .toList(),
    );
  }
}
