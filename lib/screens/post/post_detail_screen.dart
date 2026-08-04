import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';
import '../../models/post.dart';
import '../../providers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/messages/messages_screen.dart';
import '../../screens/nearby/nearby_screen.dart';
import '../../screens/post/create_post_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../services/auth_guard.dart';
import '../../services/api_service.dart';
import '../../services/navigation_service.dart';
import '../../widgets/navigation/app_nav_rail.dart';
import '../../widgets/post/comment_composer.dart';
import '../../widgets/post/comment_thread.dart';
import '../../widgets/post/post_action_bar.dart';

class PostDetailScreen extends StatefulWidget {
  final String postId;
  final bool focusCommentsOnOpen;

  const PostDetailScreen({
    super.key,
    required this.postId,
    this.focusCommentsOnOpen = false,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late Future<Map<String, dynamic>> _postFuture;
  Map<String, dynamic>? _replyTarget;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _commentFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (!requireAuth(context)) return;
    _postFuture = ApiService.fetchPostById(widget.postId);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitComment(String text) async {
    if (_replyTarget != null) {
      final replyId = _replyTarget!['id']?.toString() ?? '';
      if (replyId.isEmpty) {
        throw ArgumentError('Reply target id cannot be empty.');
      }
      await ApiService.replyComment(replyId, text);
    } else {
      if (widget.postId.isEmpty) {
        throw ArgumentError('Post id cannot be empty.');
      }
      await ApiService.createComment(widget.postId, text);
    }

    if (!mounted) return;
    setState(() {
      _replyTarget = null;
      _postFuture = ApiService.fetchPostById(widget.postId);
    });
  }

  Future<void> _handleLikeComment(String commentId) async {
    if (commentId.isEmpty) {
      throw ArgumentError('Comment id cannot be empty.');
    }
    await ApiService.likeComment(commentId);
    if (!mounted) return;
    setState(() {
      _postFuture = ApiService.fetchPostById(widget.postId);
    });
  }

  void _handleReply(Map<String, dynamic> comment) {
    setState(() {
      _replyTarget = comment;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          appBar: AppBar(
            backgroundColor: AppColors.surfacePrimary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(TablerIcons.arrow_left),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Post'),
          ),
          body: SafeArea(
            child: Row(
              children: [
                AppNavRail(
                  activeItem: AppNavItem.home,
                  compact: compact,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                ),
                Expanded(
                  child: FutureBuilder<Map<String, dynamic>>(
                    future: _postFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Failed to load post',
                                style: TextStyle(color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => setState(
                                  () => _postFuture = ApiService.fetchPostById(
                                    widget.postId,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accentPrimary,
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }

                      final post = snapshot.data ?? {};
                      final comments = _normalizeComments(post['comments']);
                      final author =
                          post['authorName']?.toString() ?? 'Unknown';
                      final title = post['title']?.toString() ?? 'Post';
                      final body = post['text']?.toString() ?? '';
                      final skill = post['skill']?.toString() ?? 'Skill';
                      final likes =
                          int.tryParse(post['likes']?.toString() ?? '') ?? 0;
                      final commentCount = comments.length;
                      final shares =
                          int.tryParse(post['shares']?.toString() ?? '') ?? 0;
                      final images = post['images'] is List
                          ? (post['images'] as List)
                                .whereType<String>()
                                .toList()
                          : <String>[];
                      final timestamp = post['createdAt']?.toString();
                      final authorHandle =
                          post['authorHandle']?.toString() ?? '';
                      final verified = post['authorVerified'] == true;
                      final postType =
                          post['type']?.toString() ?? 'announcement';
                      final authorId =
                          post['authorId']?.toString() ??
                          post['author']?['id']?.toString() ??
                          post['author']?['_id']?.toString() ??
                          '';

                      if (widget.focusCommentsOnOpen && mounted) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted) return;
                          _scrollController.animateTo(
                            _scrollController.position.maxScrollExtent,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                          FocusScope.of(
                            context,
                          ).requestFocus(_commentFocusNode);
                        });
                      }

                      final isWide = constraints.maxWidth >= 1000;
                      return Padding(
                        padding: const EdgeInsets.all(14),
                        child: isWide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: _buildPostPanel(
                                      author,
                                      authorHandle,
                                      verified,
                                      timestamp,
                                      title,
                                      body,
                                      images,
                                      skill,
                                      likes,
                                      commentCount,
                                      shares,
                                      postType,
                                      authorId,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  SizedBox(
                                    width: 420,
                                    child: _buildCommentsPanel(comments),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _buildPostPanel(
                                    author,
                                    authorHandle,
                                    verified,
                                    timestamp,
                                    title,
                                    body,
                                    images,
                                    skill,
                                    likes,
                                    commentCount,
                                    shares,
                                    postType,
                                    authorId,
                                  ),
                                  const SizedBox(height: 14),
                                  Expanded(
                                    child: _buildCommentsPanel(comments),
                                  ),
                                ],
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MessagesScreen()),
        );
        break;
      case AppNavItem.profile:
        final userId = AuthProvider.userId ?? '';
        if (userId.isEmpty) {
          return;
        }
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
        );
        break;
    }
  }

  void _openProfile() {
    final userId = AuthProvider.userId ?? '';
    if (userId.isEmpty) {
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)));
  }

  Widget _buildPostPanel(
    String author,
    String authorHandle,
    bool verified,
    String? timestamp,
    String title,
    String body,
    List<String> images,
    String skill,
    int likes,
    int commentCount,
    int shares,
    String postType,
    String authorId,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: authorId.isNotEmpty
                    ? () => PostNavigationService.openProfile(
                        context,
                        userId: authorId,
                      )
                    : null,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.purple,
                  child: Text(
                    author.isNotEmpty ? author[0] : 'U',
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: authorId.isNotEmpty
                              ? () => PostNavigationService.openProfile(
                                  context,
                                  userId: authorId,
                                )
                              : null,
                          child: Text(
                            author,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (verified) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentPrimary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Verified',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (authorHandle.isNotEmpty)
                          Text(
                            '@$authorHandle',
                            style: const TextStyle(
                              color: AppColors.textHint,
                              fontSize: 12,
                            ),
                          ),
                        if (authorHandle.isNotEmpty) const SizedBox(width: 8),
                        Text(
                          _formatTimeAgo(timestamp),
                          style: const TextStyle(
                            color: AppColors.textHint,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            body,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          if (images.isNotEmpty) ...[
            const SizedBox(height: 14),
            _buildImageGrid(images),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              skill,
              style: const TextStyle(
                color: AppColors.accentPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          PostActionBar(
            post: Post.fromJson({
              '_id': widget.postId,
              'title': title,
              'body': body,
              'skill': skill,
              'likes': likes,
              'comments': commentCount,
              'shares': shares,
              'images': images,
              'type': postType,
              'author': {'name': author},
            }),
            likeCount: likes,
            commentCount: commentCount,
            shareCount: shares,
            onCommentTap: () => PostNavigationService.openPostDetail(
              context,
              postId: widget.postId,
              focusComments: true,
            ),
            onShareTap: () => PostNavigationService.openShareComposer(
              context,
              title: title,
              initialText: body,
            ),
            onPrimaryTap: () => PostNavigationService.handlePrimaryAction(
              context,
              type: postType,
              postId: widget.postId,
              userId: null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsPanel(List<Map<String, dynamic>> comments) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
            child: Text(
              'Comments (${comments.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SingleChildScrollView(
                child: CommentThread(
                  comments: comments,
                  onReply: _handleReply,
                  onLike: _handleLikeComment,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: CommentComposer(
              onSubmit: _submitComment,
              mode: _replyTarget != null
                  ? ComposerMode.reply
                  : ComposerMode.newComment,
              placeholder: _replyTarget != null
                  ? 'Reply to @${_replyTarget!['authorHandle'] ?? 'user'}…'
                  : 'Write a comment…',
              onCancelReply: _replyTarget != null
                  ? () {
                      setState(() {
                        _replyTarget = null;
                      });
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(List<String> images) {
    if (images.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          images.first,
          fit: BoxFit.cover,
          height: 240,
          width: double.infinity,
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(images[0], fit: BoxFit.cover, height: 180),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              if (images.length > 1)
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      images[1],
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              if (images.length > 2)
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      images[2],
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _normalizeComments(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map<Map<String, dynamic>>((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return [];
  }

  String _formatTimeAgo(String? isoString) {
    if (isoString == null) return 'now';
    final parsed = DateTime.tryParse(isoString);
    if (parsed == null) return 'now';

    final diff = DateTime.now().difference(parsed);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${parsed.month}/${parsed.day}/${parsed.year.toString().substring(2)}';
  }
}
