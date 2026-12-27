class PostModel {
  const PostModel({
    required this.id,
    required this.userId,
    required this.fotoUrl,
    required this.deskripsi,
    required this.namaTempat,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.createdAt,
    this.username,
    this.likeCount = 0,
    this.isLiked = false,
    this.commentCount = 0,
  });

  final String id;
  final String userId;
  final String fotoUrl;
  final String deskripsi;
  final String namaTempat;
  final double lat;
  final double lng;
  final int rating;
  final DateTime createdAt;

  /// Field tampilan opsional, diisi dari join `profiles`, agregat `likes`,
  /// dan `comments(count)` saat mengambil data.
  final String? username;
  final int likeCount;
  final bool isLiked;
  final int commentCount;

  factory PostModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'];
    return PostModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      fotoUrl: map['foto_url'] as String,
      deskripsi: map['deskripsi'] as String,
      namaTempat: map['nama_tempat'] as String,
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      rating: (map['rating'] as num).toInt(),
      createdAt: DateTime.parse(map['created_at'] as String),
      username: profile is Map
          ? profile['username'] as String?
          : map['username'] as String?,
      likeCount: (map['like_count'] as num?)?.toInt() ?? 0,
      isLiked: map['is_liked'] as bool? ?? false,
      commentCount: (map['comment_count'] as num?)?.toInt() ?? 0,
    );
  }

  PostModel copyWith({int? likeCount, bool? isLiked, int? commentCount}) =>
      PostModel(
        id: id,
        userId: userId,
        fotoUrl: fotoUrl,
        deskripsi: deskripsi,
        namaTempat: namaTempat,
        lat: lat,
        lng: lng,
        rating: rating,
        createdAt: createdAt,
        username: username,
        likeCount: likeCount ?? this.likeCount,
        isLiked: isLiked ?? this.isLiked,
        commentCount: commentCount ?? this.commentCount,
      );

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'foto_url': fotoUrl,
    'deskripsi': deskripsi,
    'nama_tempat': namaTempat,
    'lat': lat,
    'lng': lng,
    'rating': rating,
  };
}
