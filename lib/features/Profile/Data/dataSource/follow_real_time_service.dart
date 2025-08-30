import 'package:social_app/features/Authentication/Data/models/user_model.dart';
import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/utils/enums.dart';
import '../models/follow_request_model.dart';
import '../models/friend_ship_model.dart';

enum FollowRequestRealtimeAction { initial, inserted, updated, deleted }
enum FriendshipRealtimeAction { initial, inserted, deleted }
enum FollowRequestSource { incoming, outgoing }

typedef FollowRequestsChangeCallback = void Function({
required List<FollowRequestModel> requests,
required FollowRequestRealtimeAction action,
required FollowRequestSource source,
});

typedef FriendshipsChangeCallback = void Function({
required List<FriendShipEntity> friendships,
required FriendshipRealtimeAction action,
});

class FollowRealtimeService {
  final SupabaseClient client;
  RealtimeChannel? incomingChannel;
  RealtimeChannel? outgoingChannel;
  RealtimeChannel? friendshipChannel;



  FollowRealtimeService(this.client);

  Future<void> loadInitialIncoming(String userId, FollowRequestsChangeCallback cb) async {
    final res = await client
        .from('follow_requests')
        .select('*, users:sender_id(*)')
        .eq('receiver_id', userId)
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    final data = (res as List).map((e) => FollowRequestModel.fromJson(e)).toList();
    cb(requests: data, action: FollowRequestRealtimeAction.initial, source: FollowRequestSource.incoming);
  }

  Future<void> loadInitialOutgoing(String userId, FollowRequestsChangeCallback cb) async {
    final res = await client
        .from('follow_requests')
        .select('id, sender_id, receiver_id, status, created_at')
        .eq('sender_id', userId)
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    final data = (res as List).map((e) => FollowRequestModel.fromJson(e)).toList();
    cb(requests: data, action: FollowRequestRealtimeAction.initial, source: FollowRequestSource.outgoing);
  }

  Future<void> loadInitialFriendships(String userId, FriendshipsChangeCallback cb) async {
    final res = await client
        .from('friendships')
        .select('*, user1:users!friendships_user1_id_fkey(*), user2:users!friendships_user2_id_fkey(*)')
        .or('user1_id.eq.$userId,user2_id.eq.$userId')
        .order('created_at', ascending: false);

    final data = (res as List).map((e) => FriendshipModel.fromJson(e)).toList();
    cb(friendships: data, action: FriendshipRealtimeAction.initial);
  }

  Future<void> subscribeIncoming(String userId, FollowRequestsChangeCallback cb) async {

    incomingChannel = client.channel('public:in_follow_requests')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'follow_requests',
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'receiver_id', value: userId),
        callback: (payload)async {
          var req = FollowRequestModel.fromJson(payload.newRecord);
          final userRes = await client
              .from('users')
              .select()
              .eq('id', req.senderId)
              .maybeSingle();

          if (userRes != null) {
            req = req.copyWith(senderUser: UserDataModel.fromJson(userRes));
          }
          cb(
            requests: [req],
            action: FollowRequestRealtimeAction.inserted,
            source: FollowRequestSource.incoming,
          );
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'follow_requests',
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'receiver_id', value: userId),
        callback: (payload)async {
          var req = FollowRequestModel.fromJson(payload.newRecord);
          final userRes = await client
              .from('users')
              .select()
              .eq('id', req.senderId)
              .maybeSingle();

          if (userRes != null) {
            req = req.copyWith(senderUser: UserDataModel.fromJson(userRes));
          }
          if (req.status == FollowRequestType.rejected ||
              req.status == FollowRequestType.accepted) {
            cb(
              requests: [req],
              action: FollowRequestRealtimeAction.deleted,
              source: FollowRequestSource.incoming,
            );
          } else {
            cb(
              requests: [req],
              action: FollowRequestRealtimeAction.updated,
              source: FollowRequestSource.incoming,
            );
          }

        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'follow_requests',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'receiver_id',
          value: userId,
        ),
        callback: (payload) {
          cb(
            requests: [FollowRequestModel.fromJson(payload.oldRecord)],
            action: FollowRequestRealtimeAction.deleted,
            source: FollowRequestSource.incoming,
          );
        },
      )

      ..subscribe();
  }

  Future<void> subscribeOutgoing(String userId, FollowRequestsChangeCallback cb) async {

    outgoingChannel = client.channel('public:out_follow_requests')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'follow_requests',
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'sender_id', value: userId),
        callback: (payload) {
          cb(
            requests: [FollowRequestModel.fromJson(payload.newRecord)],
            action: FollowRequestRealtimeAction.inserted,
            source: FollowRequestSource.outgoing,
          );
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'follow_requests',
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'sender_id', value: userId),
        callback: (payload) {
          cb(
            requests: [FollowRequestModel.fromJson(payload.newRecord)],
            action: FollowRequestRealtimeAction.updated,
            source: FollowRequestSource.outgoing,
          );
        },
      )..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'follow_requests',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'sender_id',
          value: userId,
        ),
        callback: (payload) {
          cb(
            requests: [FollowRequestModel.fromJson(payload.oldRecord)],
            action: FollowRequestRealtimeAction.deleted,
            source: FollowRequestSource.outgoing,
          );
        },
      )
      ..subscribe();
  }
  Future<void> subscribeToFriendships(String userId, FriendshipsChangeCallback cb) async {
    friendshipChannel = client.channel('public:friendships')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'friendships',
        callback: (payload) {
          final f = FriendshipModel.fromJson(payload.newRecord);
          if (f.user1Id == userId || f.user2Id == userId) {
            cb(friendships: [f], action: FriendshipRealtimeAction.inserted);
          }
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'friendships',
        callback: (payload) {
          final f = FriendshipModel.fromJson(payload.oldRecord);
            cb(friendships: [f], action: FriendshipRealtimeAction.deleted);

        },
      )
      ..subscribe();
  }

  Future<void> initFollowRequests(String userId, FollowRequestsChangeCallback cb) async {
    await loadInitialIncoming(userId, cb);
    await loadInitialOutgoing(userId, cb);
    await subscribeIncoming(userId, cb);
    await subscribeOutgoing(userId, cb);
  }

  Future<void> initFriendships(String userId, FriendshipsChangeCallback cb) async {
    await loadInitialFriendships(userId, cb);
    await subscribeToFriendships(userId, cb);
  }

  Future<void> unsubscribeAll() async {
    if (incomingChannel != null) {
      await client.removeChannel(incomingChannel!);
      incomingChannel = null;
    }
    if (outgoingChannel != null) {
      await client.removeChannel(outgoingChannel!);
      outgoingChannel = null;
    }
    if (friendshipChannel != null) {
      await client.removeChannel(friendshipChannel!);
      friendshipChannel = null;
    }
  }

}
