import 'dart:async';
import 'package:social_app/features/Authentication/Data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef LikeChangeCallback = void Function({
required String postId,
required List<UserDataModel> likes,
required LikeRealtimeAction action,
});

enum LikeRealtimeAction { initial, inserted, deleted }
class LikeRealtimeService {
  final SupabaseClient client;

  LikeRealtimeService(this.client);

  final Map<String, RealtimeChannel> _channels = {};

  Future<void> loadInitialLikes(String postId, LikeChangeCallback callback) async {
    final response = await client
        .from('likes')
        .select('*, users(*)')
        .eq('post_id', postId);
    final likes = (response as List)
        .map((e) => UserDataModel.fromJson(e['users']))
        .toList();

    callback(postId: postId, likes: likes, action: LikeRealtimeAction.initial);
  }

  Future<void> subscribeToLikes(String postId, LikeChangeCallback callback) async {
    if (_channels.containsKey(postId)) return;

    final channel = client.channel('public:likes:post_$postId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'likes',
        filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'post_id',
            value: postId),
        callback: (payload) async {
          final updatedLikes = await _fetchLikes(postId);
          callback(
            postId: postId,
            likes: updatedLikes,
            action: LikeRealtimeAction.inserted,
          );
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'likes',
        callback: (payload) async {
          final updatedLikes = await _fetchLikes(postId);
          callback(
            postId: postId,
            likes: updatedLikes,
            action: LikeRealtimeAction.deleted,
          );
          },
      )
      ..subscribe();

    _channels[postId] = channel;
  }

  Future<void> unsubscribe(String postId) async {
    final channel = _channels[postId];
    if (channel != null) {
      await client.removeChannel(channel);
      _channels.remove(postId);
    }
  }

  Future<List<UserDataModel>> _fetchLikes(String postId) async {
    final response = await client
        .from('likes')
        .select('*, users(*)')
        .eq('post_id', postId);
final result=(response as List)
    .map((e) => UserDataModel.fromJson(e['users']))
    .toList();
    return result;
  }
}
