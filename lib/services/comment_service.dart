import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/comment_model.dart';

class CommentService {
  const CommentService._();

  // FK eksplisit wajib agar PostgREST tidak mengembalikan HTTP 300.
  static const String _commentSelect =
      '*, profiles!comments_user_id_fkey(username)';

  static SupabaseClient get _client => Supabase.instance.client;

  static Future<List<CommentModel>> fetchComments(String postId) async {
    try {
      final rows = await _client
          .from('comments')
          .select(_commentSelect)
          .eq('post_id', postId)
          .order('created_at', ascending: true);
      return rows.map(CommentModel.fromMap).toList();
    } catch (error) {
      _logError('CommentService.fetchComments', error);
      rethrow;
    }
  }

  static Future<CommentModel> addComment({
    required String postId,
    required String isi,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw AuthException(
        'Silakan masuk terlebih dahulu untuk mengirim komentar.',
      );
    }
    final text = isi.trim();
    if (text.isEmpty) {
      throw Exception('Komentar tidak boleh kosong.');
    }
    try {
      final row = await _client
          .from('comments')
          .insert({'post_id': postId, 'user_id': user.id, 'isi': text})
          .select(_commentSelect)
          .single();
      return CommentModel.fromMap(row);
    } catch (error) {
      _logError('CommentService.addComment', error);
      rethrow;
    }
  }
}

void _logError(String scope, Object error) {
  if (error is PostgrestException) {
    debugPrint(
      '[$scope] PostgrestException code=${error.code} '
      'message=${error.message} details=${error.details} hint=${error.hint}',
    );
    return;
  }
  debugPrint('[$scope] ${error.runtimeType}: $error');
}
