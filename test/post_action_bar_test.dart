import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilllink/models/post.dart';
import 'package:skilllink/providers/auth_provider.dart';
import 'package:skilllink/providers/conversation_provider.dart';
import 'package:skilllink/screens/post/post_detail_screen.dart';
import 'package:skilllink/widgets/messages/application_sent_card.dart';
import 'package:skilllink/widgets/post/post_action_bar.dart';

class _TestNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushedRoutes = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route);
  }
}

void main() {
  setUp(() {
    AuthProvider.token = 'test-token';
  });

  tearDown(() {
    AuthProvider.clear();
  });

  testWidgets('shows Hire for skill showcase posts', (tester) async {
    final post = Post(
      id: '1',
      title: 'Need help',
      text: 'Body',
      authorName: 'Mina',
      authorId: 'user-1',
      authorAvatarUrl: null,
      category: 'Plumbing',
      skillTags: const ['fixing'],
      type: 'skill_showcase',
      images: const [],
      likes: 3,
      comments: 2,
      shares: 1,
      isPinned: false,
      createdAt: null,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PostActionBar(post: post)),
      ),
    );

    expect(find.text('Hire'), findsOneWidget);
    expect(find.text('Apply'), findsNothing);
  });

  testWidgets('shows Apply for wanted posts', (tester) async {
    final post = Post(
      id: '2',
      title: 'Looking for help',
      text: 'Body',
      authorName: 'Mina',
      authorId: 'user-2',
      authorAvatarUrl: null,
      category: 'Plumbing',
      skillTags: const ['fixing'],
      type: 'wanted',
      images: const [],
      likes: 3,
      comments: 2,
      shares: 1,
      isPinned: false,
      createdAt: null,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PostActionBar(post: post)),
      ),
    );

    expect(find.text('Apply'), findsOneWidget);
    expect(find.text('Hire'), findsNothing);
  });

  testWidgets('application sent card routes to post detail when requested', (
    tester,
  ) async {
    final observer = _TestNavigatorObserver();
    final request = RequestCardItem(
      id: 'req-1',
      recipientName: 'Mina',
      status: 'Pending',
      skillTag: 'Plumbing',
      description: 'Looking for a handyman',
      postId: 'post-123',
    );

    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        home: Scaffold(body: ApplicationSentCard(request: request)),
      ),
    );

    await tester.tap(find.text('View Post'));
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes, isNotEmpty);
    expect(find.byType(PostDetailScreen), findsOneWidget);
  });
}
