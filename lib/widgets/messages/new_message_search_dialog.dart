import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../services/api_service.dart';
import '../common/glass_container.dart';

class NewMessageSearchDialog extends StatefulWidget {
  const NewMessageSearchDialog({super.key, required this.onUserSelected});

  final ValueChanged<Map<String, dynamic>> onUserSelected;

  @override
  State<NewMessageSearchDialog> createState() => _NewMessageSearchDialogState();
}

class _NewMessageSearchDialogState extends State<NewMessageSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];
  String _error = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _performSearch);
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _error = '';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final users = await ApiService.searchUsers(query);
      if (!mounted) return;
      setState(() {
        _results = users;
        _error = '';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _results = [];
        _error = 'Unable to search users. Please try again.';
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _selectUser(Map<String, dynamic> user) {
    widget.onUserSelected(user);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallPhone = screenSize.width < 360;
    final maxWidth = screenSize.width < 640 ? screenSize.width - 32 : 620.0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: isSmallPhone ? 12 : 20,
          vertical: 24,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: screenSize.height * 0.75,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF16151F).withOpacity(0.72),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        isSmallPhone ? 16 : 20,
                        20,
                        isSmallPhone ? 16 : 20,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'New message',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    TablerIcons.x,
                                    color: Colors.white70,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.10),
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Search by name or username…',
                                hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.35),
                                ),
                                prefixIcon: const Icon(
                                  TablerIcons.search,
                                  color: Colors.white54,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _buildResultContent(isSmallPhone),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultContent(bool isSmallPhone) {
    if (_isLoading) {
      return const Padding(
        key: ValueKey('loading'),
        padding: EdgeInsets.all(28),
        child: Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: Color(0xFF8D80FF),
            ),
          ),
        ),
      );
    }

    if (_error.isNotEmpty) {
      return Padding(
        key: const ValueKey('error'),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            _error,
            style: const TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_results.isEmpty) {
      return Padding(
        key: const ValueKey('empty'),
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Text(
            _searchController.text.trim().isEmpty
                ? 'Start typing to find people'
                : 'No users found',
            style: const TextStyle(color: Colors.white54),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      key: const ValueKey('results'),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _results.length,
      separatorBuilder: (_, __) =>
          Divider(color: Colors.white.withOpacity(0.06), height: 1),
      itemBuilder: (context, index) {
        final user = _results[index];
        final name = user['name']?.toString() ?? 'Unknown';
        final username = user['username']?.toString() ?? '';
        final skills = (user['skills'] as List<dynamic>?)?.cast<String>() ?? [];
        final topSkill = skills.isNotEmpty ? skills.first : '';

        return FadeSlideIn(
          delay: Duration(milliseconds: index * 20),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _selectUser(user),
              hoverColor: Colors.white.withOpacity(0.04),
              splashColor: const Color(0xFF6C5DD3).withOpacity(0.2),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallPhone ? 14 : 20,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 21,
                      backgroundColor: const Color(0xFF2A2838),
                      backgroundImage:
                          user['avatarUrl'] != null &&
                              user['avatarUrl'].toString().isNotEmpty
                          ? NetworkImage(user['avatarUrl'].toString())
                                as ImageProvider
                          : null,
                      child:
                          (user['avatarUrl'] == null ||
                              user['avatarUrl'].toString().isEmpty)
                          ? Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'U',
                              style: const TextStyle(color: Colors.white),
                            )
                          : null,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            username.isNotEmpty ? '@$username' : 'No username',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (topSkill.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C5DD3), Color(0xFF8D80FF)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          topSkill,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
