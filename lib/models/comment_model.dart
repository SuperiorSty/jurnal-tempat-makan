class CommentModel {
  const CommentModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.isi,
    required this.createdAt,
    this.username,
  });

  final String id;
  final String postId;
  final String userId;
  final String isi;
  final DateTime createdAt;

  /// Opsional, diisi dari join `profiles` saat detail komentar dibuat.
  final String? username;

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'];
    return CommentModel(
      id: map['id'] as String,
      postId: map['post_id'] as String,
      userId: map['user_id'] as String,
      isi: map['isi'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      username: profile is Map
          ? profile['username'] as String?
          : map['username'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'post_id': postId,
    'user_id': userId,
    'isi': isi,
  };
}
