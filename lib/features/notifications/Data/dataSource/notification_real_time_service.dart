import 'dart:async';
import 'package:social_app/features/notifications/Data/models/notification_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef NotificationChangeCallback = void Function({
required List<NotificationModel> notifications,
required NotificationRealtimeAction action,
});

enum NotificationRealtimeAction {
  initial,
  inserted,
  updated,
  deleted,
}


class NotificationRealtimeService {
  final SupabaseClient client;

  NotificationRealtimeService(this.client);

  RealtimeChannel? _channel;

  Future<void> loadInitialNotifications(String userId, NotificationChangeCallback callback) async {
    final response = await client
        .from('notifications')
        .select('*, users:sender_id(*)')
        .eq('receiver_id', userId)
        .order('created_at', ascending: false);

    final notifications = (response as List)
        .map((e) => NotificationModel.fromJson(e))
        .toList();

    callback(notifications: notifications, action: NotificationRealtimeAction.initial);
  }

  Future<void> subscribeToNotifications(String userId, NotificationChangeCallback callback) async {
    if (_channel != null) return;

    _channel = client.channel('public:notifications:receiver_$userId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'receiver_id',
          value: userId,
        ),
        callback: (payload) async {
          final response = await client
              .from('notifications')
              .select('*, users:sender_id(*)')
              .eq('id', payload.newRecord['id'])
              .maybeSingle();

          if (response != null) {
            final newNotification = NotificationModel.fromJson(response);
            callback(
              notifications: [newNotification],
              action: NotificationRealtimeAction.inserted,
            );
          }
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'receiver_id',
          value: userId,
        ),
        callback: (payload) async {
          final response = await client
              .from('notifications')
              .select('*, users:sender_id(*)')
              .eq('id', payload.newRecord['id'])
              .maybeSingle();

          if (response != null) {
            final updatedNotification = NotificationModel.fromJson(response);
            callback(
              notifications: [updatedNotification],
              action: NotificationRealtimeAction.updated,
            );
          }
        },
      )..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'receiver_id',
          value: userId,
        ),
        callback: (payload) async {
            callback(
              notifications: [NotificationModel.fromJson(payload.oldRecord)],
              action: NotificationRealtimeAction.deleted,
            );
        },
      )

      ..subscribe();
  }

  Future<void> unsubscribe() async {
    if (_channel != null) {
      await client.removeChannel(_channel!);
      _channel = null;
    }
  }
}
