import 'package:flutter_test/flutter_test.dart';
import 'package:skilllink/models/post.dart';

void main() {
  test('Post.fromJson maps backend post payload fields into UI fields', () {
    final post = Post.fromJson({
      '_id': 'post-1',
      'title': 'Rainproof Bathroom Repipe',
      'body': 'Installed a complete rainproof bathroom repipe.',
      'category': 'Plumbing',
      'skills': ['Plumbing', 'Repair'],
      'type': 'skill_showcase',
      'images': ['https://example.com/image.jpg'],
      'likes': ['user-1', 'user-2', 'user-3'],
      'comments': ['c1', 'c2'],
      'shares': ['user-4'],
      'createdAt': '2026-08-04T00:00:00.000Z',
      'author': {
        'name': 'Anita Reyes',
        'avatarUrl': 'https://example.com/avatar.jpg',
      },
    });

    expect(post.id, 'post-1');
    expect(post.authorName, 'Anita Reyes');
    expect(post.text, 'Installed a complete rainproof bathroom repipe.');
    expect(post.title, 'Rainproof Bathroom Repipe');
    expect(post.skillTags, ['Plumbing', 'Repair']);
    expect(post.category, 'Plumbing');
    expect(post.likes, 3);
    expect(post.comments, 2);
    expect(post.shares, 1);
    expect(post.images, ['https://example.com/image.jpg']);
  });
}
