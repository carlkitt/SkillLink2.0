import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../models/post.dart';
import '../../services/navigation_service.dart';
import '../common/ui_effects.dart';
import '../post/post_action_bar.dart';

/// Post card matching the Home feed spec: header, type pill, responsive
/// image area, engagement summary, inline recent comment preview and
/// action bar — now with entrance, press, and like animations.
class PostCard extends StatefulWidget {
  final Post? post;

  /// Position of this card within its list. Used only to stagger the
  /// entrance animation slightly per card (purely cosmetic).
  final int index;

  const PostCard({Key? key, this.post, this.index = 0}) : super(key: key);

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with TickerProviderStateMixin {
  bool liked = false;
  bool _pressed = false;
  bool _hovering = false;

  late final AnimationController _heartPopController;
  late final Animation<double> _heartScale;
  late final Animation<double> _heartOpacity;
  late final PageController _imageController;
  int _currentImagePage = 0;

  static const _accent = Color(0xFF8B5CF6);
  static const _cardBg = Color(0xFF16151F);

  @override
  void initState() {
    super.initState();
    _loadLikeState();

    _heartPopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.4,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
    ]).animate(_heartPopController);
    _heartOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 50),
    ]).animate(_heartPopController);

    _imageController = PageController();
  }

  @override
  void didUpdateWidget(covariant PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post?.id != widget.post?.id) {
      liked = false;
      _currentImagePage = 0;
      _loadLikeState();
    }
  }

  @override
  void dispose() {
    _heartPopController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _loadLikeState() async {
    final prefs = await SharedPreferences.getInstance();
    final id = widget.post?.id ?? '';
    if (id.isNotEmpty) {
      final saved = prefs.getBool('post_liked_$id');
      if (mounted) {
        setState(() {
          liked = saved ?? false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          liked = false;
        });
      }
    }
  }

  Future<void> _saveLikeState(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final id = widget.post?.id ?? '';
    if (id.isNotEmpty) {
      await prefs.setBool('post_liked_$id', value);
    }
  }

  Future<void> _toggleLike() async {
    final newValue = !liked;
    setState(() => liked = newValue);
    await _saveLikeState(newValue);
  }

  void _handleDoubleTapImage() {
    if (!liked) {
      _toggleLike();
    }
    _heartPopController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final author = post?.authorName ?? 'User Name';
    final title = post?.title ?? 'Post';
    final text = post?.text ?? 'Post body text goes here.';
    final skill = post?.category.isNotEmpty == true ? post!.category : 'Skill';
    final typeLabel = (post?.type ?? 'announcement')
        .replaceAll('_', ' ')
        .toUpperCase();
    final skillTags = post?.skillTags ?? <String>[];
    final likes = post?.likes ?? 0;
    final comments = post?.comments ?? 0;
    final shares = post?.shares ?? 0;
    final imageList = post?.images ?? <String>[];
    final displayedLikes = likes + (liked ? 1 : 0);
    final isSmallPhone = MediaQuery.of(context).size.width < 360;

    final card = MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: post != null && post.id.isNotEmpty
            ? () =>
                  PostNavigationService.openPostDetail(context, postId: post.id)
            : null,
        child: AnimatedScale(
          scale: _pressed ? 0.99 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(10.0),
              border: Border.all(
                color: _hovering
                    ? _accent.withOpacity(0.45)
                    : Colors.transparent,
                width: 1,
              ),
              boxShadow: _hovering
                  ? [
                      BoxShadow(
                        color: _accent.withOpacity(0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : const [],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, post, author, typeLabel, isSmallPhone),
                  const SizedBox(height: 12),
                  if (title.isNotEmpty) ...[
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: isSmallPhone ? 14 : 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      color: Colors.white70,
                      height: 1.35,
                      fontSize: isSmallPhone ? 13 : 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (imageList.isNotEmpty) _buildImageArea(imageList),
                  if (imageList.isNotEmpty) const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _pillOutlined(skill, isSmallPhone),
                      if (skillTags.isNotEmpty)
                        ...skillTags
                            .take(2)
                            .map((tag) => _pillMuted(tag, isSmallPhone)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.2),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Text(
                      '$displayedLikes people liked this · $comments comments · $shares shares',
                      key: ValueKey('$displayedLikes-$comments-$shares'),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.white54),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => PostNavigationService.openPostDetail(
                      context,
                      postId: post?.id ?? '',
                      focusComments: true,
                    ),
                    child: const Text(
                      'Be the first to comment...',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 20),
                  PostActionBar(
                    post: post,
                    liked: liked,
                    onLikeTap: _toggleLike,
                    onCommentTap: () => PostNavigationService.openPostDetail(
                      context,
                      postId: post?.id ?? '',
                      focusComments: true,
                    ),
                    onShareTap: () => PostNavigationService.openShareComposer(
                      context,
                      title: title,
                      initialText: text,
                    ),
                    onPrimaryTap: () =>
                        PostNavigationService.handlePrimaryAction(
                          context,
                          type: post?.type,
                          postId: post?.id,
                          userId: post?.authorId,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return FadeSlideIn(index: widget.index, child: card);
  }

  Widget _buildHeader(
    BuildContext context,
    Post? post,
    String author,
    String typeLabel,
    bool isSmallPhone,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: post != null && post.authorId.isNotEmpty
              ? () => PostNavigationService.openProfile(
                  context,
                  userId: post.authorId,
                )
              : null,
          child: CircleAvatar(
            backgroundColor: Colors.purple,
            backgroundImage:
                post?.authorAvatarUrl != null &&
                    post!.authorAvatarUrl!.isNotEmpty
                ? NetworkImage(post.authorAvatarUrl!)
                : null,
            child:
                post?.authorAvatarUrl == null || post!.authorAvatarUrl!.isEmpty
                ? Text(author.isNotEmpty ? author[0].toUpperCase() : 'U')
                : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: post != null && post.authorId.isNotEmpty
                    ? () => PostNavigationService.openProfile(
                        context,
                        userId: post.authorId,
                      )
                    : null,
                child: Text(
                  author,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: isSmallPhone ? 15 : null,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '2h',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            color: Color(0xFF3E6FE0),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 12),
        ),
        const SizedBox(width: 8),
        _pillFilled(typeLabel, isSmallPhone),
        IconButton(
          onPressed: () {},
          icon: const Icon(TablerIcons.dots, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _pillFilled(String label, bool isSmallPhone) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: isSmallPhone ? 8 : 10,
      vertical: 4,
    ),
    decoration: BoxDecoration(
      color: _accent,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: Colors.white,
        fontSize: isSmallPhone ? 10 : 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _pillOutlined(String label, bool isSmallPhone) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: isSmallPhone ? 8 : 10,
      vertical: 4,
    ),
    decoration: BoxDecoration(
      border: Border.all(color: _accent),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: TextStyle(color: _accent, fontSize: isSmallPhone ? 10 : null),
    ),
  );

  Widget _pillMuted(String label, bool isSmallPhone) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: isSmallPhone ? 6 : 8,
      vertical: 4,
    ),
    decoration: BoxDecoration(
      color: const Color(0xFF2A2838),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: TextStyle(color: Colors.white70, fontSize: isSmallPhone ? 10 : 12),
    ),
  );

  Widget _buildImageArea(List images) {
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onDoubleTap: _handleDoubleTapImage,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 230,
              width: double.infinity,
              child: images.length == 1
                  ? _networkImage(images.first.toString())
                  : Stack(
                      children: [
                        PageView.builder(
                          controller: _imageController,
                          itemCount: images.length,
                          onPageChanged: (i) =>
                              setState(() => _currentImagePage = i),
                          itemBuilder: (context, i) =>
                              _networkImage(images[i].toString()),
                        ),
                        Positioned(
                          bottom: 8,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(images.length, (i) {
                              final active = i == _currentImagePage;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: active ? 16 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: active ? _accent : Colors.white38,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          IgnorePointer(
            child: FadeTransition(
              opacity: _heartOpacity,
              child: ScaleTransition(
                scale: _heartScale,
                child: const Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 90,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 14)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _networkImage(String url) {
    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ShimmerBox(height: 230);
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: Colors.black26,
        child: const Center(
          child: Icon(TablerIcons.photo, size: 48, color: Colors.white38),
        ),
      ),
    );
  }
}
