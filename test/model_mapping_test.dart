import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas/models/comment_model.dart';
import 'package:project_uas/models/post_model.dart';

void main() {
  test('PostModel.fromMap membaca join profil dan agregat interaksi', () {
    final post = PostModel.fromMap({
      'id': 'p1',
      'user_id': 'u1',
      'foto_url': 'https://example.com/foto.jpg',
      'deskripsi': 'Enak',
      'nama_tempat': 'Warung Contoh',
      'lat': -8.5,
      'lng': 115.2,
      'rating': 4,
      'created_at': '2026-12-26T10:00:00Z',
      'profiles': {'username': 'dika.makan'},
      'like_count': 38,
      'is_liked': true,
      'comment_count': 2,
    });

    expect(post.username, 'dika.makan');
    expect(post.likeCount, 38);
    expect(post.isLiked, isTrue);
    expect(post.commentCount, 2);
  });

  test('PostModel.copyWith hanya mengubah field interaksi', () {
    final post = PostModel(
      id: 'p1',
      userId: 'u1',
      fotoUrl: 'https://example.com/foto.jpg',
      deskripsi: 'Enak',
      namaTempat: 'Warung Contoh',
      lat: -8.5,
      lng: 115.2,
      rating: 4,
      createdAt: DateTime.utc(2026, 12, 26),
      username: 'dika.makan',
      likeCount: 38,
      isLiked: true,
      commentCount: 2,
    );

    final updated = post.copyWith(
      isLiked: false,
      likeCount: 37,
      commentCount: 3,
    );

    expect(updated.namaTempat, post.namaTempat);
    expect(updated.isLiked, isFalse);
    expect(updated.likeCount, 37);
    expect(updated.commentCount, 3);
  });

  test('CommentModel.fromMap membaca username dari join FK eksplisit', () {
    final comment = CommentModel.fromMap({
      'id': 'c1',
      'post_id': 'p1',
      'user_id': 'u2',
      'isi': 'Setuju!',
      'created_at': '2026-12-26T10:05:00Z',
      'profiles': {'username': 'nadia.sari'},
    });

    expect(comment.username, 'nadia.sari');
    expect(comment.isi, 'Setuju!');
  });
}
