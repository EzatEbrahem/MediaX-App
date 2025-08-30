import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post_model.dart';

typedef PostChangeCallback = void Function(PostModel post, PostRealtimeAction action);

enum PostRealtimeAction { initial, inserted, updated, deleted }

class PostRealtimeService {
  final SupabaseClient client;

  PostRealtimeService(this.client);

  RealtimeChannel? _channel;

  Future<void> loadInitialPosts(PostChangeCallback callback) async {
    final friendIds = await _getFriendIds();
    if (friendIds.isEmpty) return;
    final response = await client
        .from('posts')
        .select('*, users(*)')
        .inFilter('user_id', friendIds)
        .order('created_at', ascending: false);
    final posts = (response as List)
        .map((json) => PostModel.fromJson(json))
        .toList();
    for (final post in posts) {
      callback(post, PostRealtimeAction.initial);
    }
  }


  Future<void> subscribeToPosts(PostChangeCallback callback) async {
    final friendIds = await _getFriendIds();
    if (friendIds.isEmpty) return;

    _channel = client.channel('public:posts')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'posts',
        callback: (payload) async {
          final postId = payload.newRecord['id'];
          final userId = payload.newRecord['user_id'];
          if (postId != null && friendIds.contains(userId)) {
            final post = await _fetchPostWithUser(postId);
            callback(post, PostRealtimeAction.inserted);
          }
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'posts',
        callback: (payload) async {
          final postId = payload.newRecord['id'];
          final userId = payload.newRecord['user_id'];

          if (postId != null && friendIds.contains(userId)) {
            final post = await _fetchPostWithUser(postId);
            callback(post, PostRealtimeAction.updated);
          }
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'posts',
        callback: (payload) {
            final post = PostModel.fromJson(payload.oldRecord);
            callback(post, PostRealtimeAction.deleted);

        },
      )
      ..subscribe();
  }


  Future<PostModel> _fetchPostWithUser( String postId) async {
    final response = await client
        .from('posts')
        .select('*, users(*)')
        .eq('id', postId)
        .single();

    return PostModel.fromJson(response);
  }
  Future<List<String>> _getFriendIds() async {
    final currentUserId = client.auth.currentUser?.id;
    if (currentUserId == null) return [];

    final friendsRes = await client
        .from('friendships')
        .select('user1_id, user2_id')
        .or('user1_id.eq.$currentUserId,user2_id.eq.$currentUserId');

    final friendIds = <String>[];

    for (final row in friendsRes) {
      if (row['user1_id'] != currentUserId) {
        friendIds.add(row['user1_id']);
      }
      if (row['user2_id'] != currentUserId) {
        friendIds.add(row['user2_id']);
      }
    }
    friendIds.add(currentUserId);
    return friendIds;
  }

  Future<void> unsubscribe() async {
    if (_channel != null) {
      await client.removeChannel(_channel!);
      _channel = null;
    }
  }
}
