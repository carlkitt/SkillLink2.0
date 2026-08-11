import 'package:flutter/material.dart';

import '../providers/auth_provider.dart';
import '../screens/messages/messages_screen.dart';
import '../screens/post/create_post_screen.dart';
import '../screens/post/post_detail_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/requests/my_requests_screen.dart';

class PostNavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static void redirectToLoginReplace() {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    nav.pushReplacementNamed('/login');
  }

  static Future<void> openProfile(
    BuildContext context, {
    String? userId,
  }) async {
    final targetUserId = (userId ?? AuthProvider.userId ?? '').trim();
    if (targetUserId.isEmpty) {
      return;
    }
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProfileScreen(userId: targetUserId)),
    );
  }

  static Future<void> openPostDetail(
    BuildContext context, {
    required String postId,
    bool focusComments = false,
  }) async {
    final targetPostId = postId.trim();
    if (targetPostId.isEmpty) {
      return;
    }
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PostDetailScreen(
          postId: targetPostId,
          focusCommentsOnOpen: focusComments,
        ),
      ),
    );
  }

  static Future<void> openShareComposer(
    BuildContext context, {
    String? title,
    String? initialText,
  }) async {
    if (!context.mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CreatePostScreen()));
  }

  static Future<void> openMessages(BuildContext context) async {
    if (!context.mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MessagesScreen()));
  }

  static Future<void> openRequestCenter(BuildContext context) async {
    if (!context.mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MyRequestsScreen()));
  }

  static Future<void> handlePrimaryAction(
    BuildContext context, {
    required String? type,
    required String? postId,
    required String? userId,
  }) async {
    final normalizedType = (type ?? '').toLowerCase();
    if (normalizedType == 'skill_showcase' ||
        normalizedType == 'skillshowcase') {
      final message = await _showRequestDialog(context, label: 'Hire');
      if (message == null || message.trim().isEmpty) {
        return;
      }
      await openMessages(context);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hire request opened in messages.')),
      );
      return;
    }

    if (normalizedType == 'wanted') {
      final message = await _showRequestDialog(context, label: 'Apply');
      if (message == null || message.trim().isEmpty) {
        return;
      }
      await openMessages(context);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application opened in messages.')),
      );
    }
  }

  static Future<String?> _showRequestDialog(
    BuildContext context, {
    required String label,
  }) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF16151F),
          title: Text('$label request'),
          content: TextField(
            controller: controller,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Add a short note',
              hintStyle: TextStyle(color: Colors.white70),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(null),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text('Send $label'),
            ),
          ],
        );
      },
    );
  }
}
