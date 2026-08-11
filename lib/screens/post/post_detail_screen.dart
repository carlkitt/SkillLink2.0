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
  Future<Map<String, dynamic>>? _postFuture;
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
      await ApiService.replyComment(replyId, text, postId: widget.postId);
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
    final postFuture = _postFuture;
    if (postFuture == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgPrimary,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000;
        final isPhone = constraints.maxWidth < 400;
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          bottomNavigationBar: compact
              ? AppNavigation(
                  activeItem: AppNavItem.home,
                  useBottomNav: true,
                  onItemSelected: _handleNavSelection,
                  onViewProfile: _openProfile,
                )
              : null,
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
                if (!compact)
                  AppNavigation(
                    activeItem: AppNavItem.home,
                    compact: compact,
                    onItemSelected: _handleNavSelection,
                    onViewProfile: _openProfile,
                  ),
                Expanded(
                  child: FutureBuilder<Map<String, dynamic>>(
                    future: postFuture,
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
                          post['authorName']?.toString() ??
                          post['author']?['name']?.toString() ??
                          'Unknown';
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
                          if (!_scrollController.hasClients) return;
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
                        padding: EdgeInsets.all(isPhone ? 10 : 14),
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
                                      isPhone,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  SizedBox(
                                    width: 420,
                                    child: _buildCommentsPanel(comments),
                                  ),
                                ],
                              )
                            // On phone/tablet the post panel's height is
                            // unpredictable (image, body length, etc.), so
                            // the whole column scrolls together instead of
                            // giving the comments panel a fixed/Expanded
                            // height that can overflow.
                            : SingleChildScrollView(
                                controller: _scrollController,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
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
                                      isPhone,
                                    ),
                                    SizedBox(height: isPhone ? 10 : 14),
                                    _buildCommentsPanel(
                                      comments,
                                      compact: true,
                                      isPhone: isPhone,
                                    ),
                                  ],
                                ),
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
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case AppNavItem.nearby:
        Navigator.of(context).pushReplacementNamed('/nearby');
        break;
      case AppNavItem.post:
        Navigator.of(context).pushReplacementNamed('/post');
        break;
      case AppNavItem.messages:
        Navigator.of(context).pushReplacementNamed('/messages');
        break;
      case AppNavItem.profile:
        Navigator.of(context).pushReplacementNamed('/profile');
        break;
    }
  }

  void _openProfile() {
    Navigator.of(context).pushReplacementNamed('/profile');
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
    bool isPhone,
  ) {
    final titleSize = isPhone ? 17.0 : 20.0;
    final bodySize = isPhone ? 13.0 : 14.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      padding: EdgeInsets.all(isPhone ? 14 : 18),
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
                  radius: isPhone ? 17 : 20,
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
                        Flexible(
                          child: GestureDetector(
                            onTap: authorId.isNotEmpty
                                ? () => PostNavigationService.openProfile(
                                    context,
                                    userId: authorId,
                                  )
                                : null,
                            child: Text(
                              author,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: isPhone ? 13 : 14,
                              ),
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
                            child: Text(
                              'Verified',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: isPhone ? 10 : 11,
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
                            style: TextStyle(
                              color: AppColors.textHint,
                              fontSize: isPhone ? 11 : 12,
                            ),
                          ),
                        if (authorHandle.isNotEmpty) const SizedBox(width: 8),
                        Text(
                          _formatTimeAgo(timestamp),
                          style: TextStyle(
                            color: AppColors.textHint,
                            fontSize: isPhone ? 11 : 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isPhone ? 12 : 16),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: titleSize,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isPhone ? 10 : 14),
          Text(
            body,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: bodySize,
            ),
          ),
          if (images.isNotEmpty) ...[
            SizedBox(height: isPhone ? 10 : 14),
            _buildImageGrid(images, isPhone),
          ],
          SizedBox(height: isPhone ? 10 : 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              skill,
              style: TextStyle(
                color: AppColors.accentPrimary,
                fontWeight: FontWeight.w600,
                fontSize: isPhone ? 12 : 14,
              ),
            ),
          ),
          SizedBox(height: isPhone ? 10 : 14),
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

  // `compact` = this panel lives inside the page's own SingleChildScrollView
  // (phone/tablet layout), so the comment list must NOT be wrapped in
  // Expanded/its own scroll view — it just lays out at its natural height
  // and the outer scroll handles the rest. On the wide desktop layout
  // (compact == false) the panel sits in a bounded-height sidebar, so it
  // keeps its own internal scroll for the comment list.
  Widget _buildCommentsPanel(
    List<Map<String, dynamic>> comments, {
    bool compact = false,
    bool isPhone = false,
  }) {
    final commentThread = CommentThread(
      comments: comments,
      onReply: _handleReply,
      onLike: _handleLikeComment,
    );

    final commentsArea = compact
        ? Padding(
            padding: EdgeInsets.all(isPhone ? 10 : 14),
            child: commentThread,
          )
        : Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SingleChildScrollView(child: commentThread),
            ),
          );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isPhone ? 14 : 18,
              vertical: isPhone ? 12 : 16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Text(
              'Comments (${comments.length})',
              style: TextStyle(
                fontSize: isPhone ? 14 : 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          commentsArea,
          Padding(
            padding: EdgeInsets.all(isPhone ? 10 : 14),
            child: CommentComposer(
              onSubmit: _submitComment,
              focusNode: _commentFocusNode,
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

  Widget _buildImageGrid(List<String> images, bool isPhone) {
    final singleHeight = isPhone ? 180.0 : 240.0;
    final rowHeight = isPhone ? 140.0 : 180.0;

    if (images.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          images.first,
          fit: BoxFit.cover,
          height: singleHeight,
          width: double.infinity,
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              images[0],
              fit: BoxFit.cover,
              height: rowHeight,
            ),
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
