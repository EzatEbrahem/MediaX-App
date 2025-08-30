import 'dart:async';
import 'package:social_app/features/Authentication/Data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef CommentLikeChangeCallback = void Function({
required String commentId,
required List<UserDataModel> likes,
required CommentLikeRealtimeAction action,
});

enum CommentLikeRealtimeAction { initial, inserted, deleted }
class CommentLikeRealtimeService {
  final SupabaseClient client;

  CommentLikeRealtimeService(this.client);

  final Map<String, RealtimeChannel> _channels = {};

  Future<void> loadInitialCommentLikes(String commentId, CommentLikeChangeCallback callback) async {
    final response = await client
        .from('comment_likes')
        .select('*, users(*)')
        .eq('comment_id', commentId);
    final likes = (response as List)
        .map((e) => UserDataModel.fromJson(e['users']))
        .toList();

    callback(commentId: commentId, likes: likes, action: CommentLikeRealtimeAction.initial);
  }

  Future<void> subscribeToCommentLikes(String commentId, CommentLikeChangeCallback callback) async {
    if (_channels.containsKey(commentId)) return;

    final channel = client.channel('public:comment_likes:comment_$commentId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'comment_likes',
        filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'comment_id',
            value: commentId),
        callback: (payload) async {
          final updatedLikes = await _fetchLikes(commentId);
          callback(
            commentId: commentId,
            likes: updatedLikes,
            action: CommentLikeRealtimeAction.inserted,
          );
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'comment_likes',
        callback: (payload) async {
          final updatedLikes = await _fetchLikes(commentId);
          callback(
            commentId: commentId,
            likes: updatedLikes,
            action: CommentLikeRealtimeAction.deleted,
          );
          },
      )
      ..subscribe();

    _channels[commentId] = channel;
  }

  Future<void> unsubscribe(String commentId) async {
    final channel = _channels[commentId];
    if (channel != null) {
      await client.removeChannel(channel);
      _channels.remove(commentId);
    }
  }

  Future<List<UserDataModel>> _fetchLikes(String commentId) async {
    final response = await client
        .from('comment_likes')
        .select('*, users(*)')
        .eq('comment_id', commentId);
final result=(response as List)
    .map((e) => UserDataModel.fromJson(e['users']))
    .toList();
    return result;
  }
}
