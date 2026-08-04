class Post {
  const Post({
    required this.id,
    required this.title,
    required this.text,
    required this.authorName,
    required this.authorId,
    required this.authorAvatarUrl,
    required this.category,
    required this.skillTags,
    required this.type,
    required this.images,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.isPinned,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String text;
  final String authorName;
  final String authorId;
  final String? authorAvatarUrl;
  final String category;
  final List<String> skillTags;
  final String type;
  final List<String> images;
  final int likes;
  final int comments;
  final int shares;
  final bool isPinned;
  final DateTime? createdAt;

  factory Post.fromJson(Map<String, dynamic> json) {
    final author = json['author'];
    final rawAuthorName = author is Map
        ? author['name']?.toString()
        : json['authorName']?.toString();
    final rawAuthorId = author is Map
        ? (author['id']?.toString() ??
              author['_id']?.toString() ??
              json['authorId']?.toString() ??
              json['author_id']?.toString())
        : (json['authorId']?.toString() ??
              json['author_id']?.toString() ??
              json['author']?.toString());
    final rawAuthorAvatar = author is Map
        ? author['avatarUrl']?.toString()
        : json['avatarUrl']?.toString();

    final title =
        json['title']?.toString() ?? json['body']?.toString() ?? 'Post';
    final text = json['body']?.toString() ?? json['text']?.toString() ?? '';
    final category =
        json['category']?.toString() ?? json['skill']?.toString() ?? '';

    final type = json['type']?.toString() ?? 'announcement';
    final skillTags = _stringListFromJson(
      json['skills'] ?? json['skillTags'] ?? json['tags'],
    );
    final images = _stringListFromJson(json['images']);
    final likes = _countFromJson(json['likes']);
    final comments = _countFromJson(json['comments']);
    final shares = _countFromJson(json['shares']);
    final isPinned = json['isPinned'] == true || json['pinned'] == true;
    final createdAt = _parseDateTime(json['createdAt']);

    return Post(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: title,
      text: text,
      authorName: rawAuthorName ?? 'User Name',
      authorId: rawAuthorId ?? '',
      authorAvatarUrl: rawAuthorAvatar,
      category: category,
      skillTags: skillTags,
      type: type,
      images: images,
      likes: likes,
      comments: comments,
      shares: shares,
      isPinned: isPinned,
      createdAt: createdAt,
    );
  }

  static List<String> _stringListFromJson(dynamic value) {
    if (value is List) {
      return value
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      return [value.trim()];
    }
    return <String>[];
  }

  static int _countFromJson(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is List) {
      return value.length;
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
