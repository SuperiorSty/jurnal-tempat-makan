import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/post_model.dart';

class MyPostsResult {
  const MyPostsResult({required this.posts, required this.totalLikes});

  final List<PostModel> posts;
  final int totalLikes;

  int get totalPosts => posts.length;
}

class PostService {
  const PostService._();

  static const String _bucket = 'post-images';

  // FK eksplisit wajib agar PostgREST tidak mengembalikan HTTP 300.
  static const String _postSelect =
      '*, profiles!posts_user_id_fkey(username), likes(user_id), '
      'comments(count)';

  static SupabaseClient get _client => Supabase.instance.client;

  static PostModel _rowToPost(Map<String, dynamic> row, String? currentUserId) {
    final likes = (row['likes'] as List?) ?? const [];
    final comments = row['comments'];
    var commentCount = 0;
    if (comments is List && comments.isNotEmpty) {
      final first = comments.first;
      commentCount = first is Map && first['count'] != null
          ? (first['count'] as num).toInt()
          : comments.length;
    }
    return PostModel.fromMap({
      ...row,
      'like_count': likes.length,
      'is_liked':
          currentUserId != null &&
          likes.any((like) => like is Map && like['user_id'] == currentUserId),
      'comment_count': commentCount,
    });
  }

  static Future<List<PostModel>> fetchPosts() async {
    try {
      final rows = await _client
          .from('posts')
          .select(_postSelect)
          .order('created_at', ascending: false);

      final currentUserId = _client.auth.currentUser?.id;
      return rows.map((row) => _rowToPost(row, currentUserId)).toList();
    } catch (error) {
      _logError('PostService.fetchPosts', error);
      rethrow;
    }
  }

  static Future<PostModel?> fetchPostById(String postId) async {
    try {
      final rows = await _client
          .from('posts')
          .select(_postSelect)
          .eq('id', postId)
          .limit(1);
      if (rows.isEmpty) return null;
      return _rowToPost(rows.first, _client.auth.currentUser?.id);
    } catch (error) {
      _logError('PostService.fetchPostById', error);
      rethrow;
    }
  }

  /// Postingan milik user yang sedang login beserta total like asli.
  static Future<MyPostsResult> fetchMyPosts() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw AuthException(
        'Silakan masuk terlebih dahulu untuk melihat postinganmu.',
      );
    }
    try {
      final rows = await _client
          .from('posts')
          .select('*, likes(post_id)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final posts = rows.map((row) {
        final likes = (row['likes'] as List?) ?? const [];
        return PostModel.fromMap({...row, 'like_count': likes.length});
      }).toList();
      final totalLikes = posts.fold<int>(
        0,
        (sum, post) => sum + post.likeCount,
      );
      return MyPostsResult(posts: posts, totalLikes: totalLikes);
    } catch (error) {
      _logError('PostService.fetchMyPosts', error);
      rethrow;
    }
  }

  static Future<void> setLike({
    required String postId,
    required bool liked,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw AuthException(
        'Silakan masuk terlebih dahulu untuk menyukai rekomendasi.',
      );
    }
    try {
      if (liked) {
        await _client.from('likes').insert({
          'post_id': postId,
          'user_id': user.id,
        });
      } else {
        await _client
            .from('likes')
            .delete()
            .eq('post_id', postId)
            .eq('user_id', user.id);
      }
    } catch (error) {
      _logError('PostService.setLike', error);
      rethrow;
    }
  }

  /// Upload ke `post-images/<user_id>/<timestamp>.jpg`, kembalikan public URL.
  static Future<String> uploadPostImage(File imageFile) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw AuthException(
        'Silakan masuk terlebih dahulu untuk membagikan rekomendasi.',
      );
    }
    final path = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage
        .from(_bucket)
        .upload(
          path,
          imageFile,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return _client.storage.from(_bucket).getPublicUrl(path);
  }

  static Future<void> createPost({
    required File imageFile,
    required String namaTempat,
    required String deskripsi,
    required int rating,
    required double lat,
    required double lng,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw AuthException(
        'Silakan masuk terlebih dahulu untuk membagikan rekomendasi.',
      );
    }
    final fotoUrl = await uploadPostImage(imageFile);
    try {
      await _client.from('posts').insert({
        'user_id': user.id,
        'foto_url': fotoUrl,
        'nama_tempat': namaTempat,
        'deskripsi': deskripsi,
        'rating': rating,
        'lat': lat,
        'lng': lng,
      });
    } catch (_) {
      // Jangan tinggalkan file yatim di Storage kalau insert gagal.
      await _removeStorageFile(fotoUrl);
      rethrow;
    }
  }

  static Future<void> deletePost({
    required String postId,
    required String fotoUrl,
  }) async {
    final deleted = await _client
        .from('posts')
        .delete()
        .eq('id', postId)
        .select('id');
    if (deleted.isEmpty) {
      throw Exception('Post tidak ditemukan atau bukan milikmu.');
    }
    await _removeStorageFile(fotoUrl);
  }

  static Future<void> updatePost({
    required String postId,
    required String namaTempat,
    required String deskripsi,
    required int rating,
  }) async {
    final updated = await _client
        .from('posts')
        .update({
          'nama_tempat': namaTempat,
          'deskripsi': deskripsi,
          'rating': rating,
        })
        .eq('id', postId)
        .select('id');
    if (updated.isEmpty) {
      throw Exception('Post tidak ditemukan atau bukan milikmu.');
    }
  }

  static Future<void> _removeStorageFile(String fotoUrl) async {
    final path = _storagePathFromPublicUrl(fotoUrl);
    if (path == null) return;
    try {
      await _client.storage.from(_bucket).remove([path]);
    } catch (_) {
      // Best effort: data post sudah terhapus walau file Storage sudah tidak ada.
    }
  }

  static String? _storagePathFromPublicUrl(String fotoUrl) {
    const marker = '/storage/v1/object/public/$_bucket/';
    final path = Uri.tryParse(fotoUrl)?.path;
    if (path == null) return null;
    final index = path.indexOf(marker);
    if (index < 0) return null;
    return path.substring(index + marker.length);
  }
}

void _logError(String scope, Object error) {
  if (error is PostgrestException) {
    debugPrint(
      '[$scope] PostgrestException type=${error.runtimeType} '
      'code=${error.code} message=${error.message} '
      'details=${error.details} hint=${error.hint}',
    );
    return;
  }
  debugPrint('[$scope] ${error.runtimeType}: $error');
}

/// Ubah error Supabase/jaringan menjadi pesan yang bisa ditampilkan ke user.
String describePostError(Object error) {
  _logError('describePostError', error);
  if (error is AuthException) return error.message;
  if (error is StorageException) {
    return 'Gagal memproses foto di server. Coba unggah ulang.';
  }
  if (error is PostgrestException) {
    final message = error.message.toLowerCase();
    if (message.contains('row-level security') ||
        message.contains('permission')) {
      return 'Kamu tidak punya akses untuk mengubah data ini.';
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup')) {
      return 'Koneksi internet bermasalah. Coba lagi.';
    }
    return 'Server menolak permintaan. Coba lagi sebentar.';
  }
  if (error is SocketException || error is TimeoutException) {
    return 'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.';
  }
  if (error is Exception) {
    final text = error.toString().replaceFirst('Exception: ', '');
    if (text.isNotEmpty &&
        !text.contains('ClientException') &&
        !text.contains('XMLHttpRequest')) {
      return text;
    }
  }
  return 'Terjadi kesalahan. Periksa koneksi internet lalu coba lagi.';
}
