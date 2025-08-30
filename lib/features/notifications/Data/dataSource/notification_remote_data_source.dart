import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/notifications/Data/models/notification_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';
import '../../../../core/services/firebase_message_service.dart';
import 'notification_real_time_service.dart';

abstract class BaseNotificationRemoteDataSource {
  Future<void> sendNotification(NotificationModel notification);
  Future<List<NotificationModel>> getUserNotifications(String userId);
  Future<void> deleteNotifications(String userId,String postId);
  Future<void> markAsRead(String notificationId);
  Future<void> loadInitialNotifications(String userId, NotificationChangeCallback callback);
  Future<void> subscribeToNotifications(String userId, NotificationChangeCallback callback);
  Future<void> unsubscribeFromNotifications();

}class NotificationRemoteDataSource implements BaseNotificationRemoteDataSource {
  final SupabaseClient client;
  final NotificationRealtimeService realtimeService;

  NotificationRemoteDataSource(this.client,this.realtimeService) ;

  @override
  Future<void> sendNotification(NotificationModel notification) async {
    try {
      await client.from('notifications').insert(notification.toJson());
      final tokenData = await client
          .from('fcm_tokens')
          .select('token')
          .eq('user_id', notification.receiverId)
          .maybeSingle();

      final fcmToken = tokenData?['token'] ?? '';
      if (fcmToken.isEmpty) {
        return;
      }
       await http.post(
        Uri.parse('https://hckwunfsphjitmgvdqro.supabase.co/functions/v1/send-notification'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${dotenv.env['SUPABASE_SERVICE_ROLE_KEY']}'},
        body: jsonEncode({
          'fcmToken': fcmToken,
          'title': notification.senderUser!.name,
          'body': notificationText(notification.type),
          'payload': {
            'postId': notification.postId ,
            'senderId': notification.senderId,}
        }),
      );

    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  @override
  Future<List<NotificationModel>> getUserNotifications(String userId) async {
    try {
      final response = await client
          .from('notifications')
          .select('*, users:sender_id(*)')
          .eq('receiver_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => NotificationModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
      rethrow;
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }


  @override
  Future<void> loadInitialNotifications(String userId, NotificationChangeCallback callback) async {
    await realtimeService.loadInitialNotifications(userId, callback);
  }

  @override
  Future<void> subscribeToNotifications(String userId, NotificationChangeCallback callback) async {
    await realtimeService.subscribeToNotifications(userId, callback);
  }

  @override
  Future<void> unsubscribeFromNotifications() async {
    await realtimeService.unsubscribe();
  }

  @override
  Future<void> deleteNotifications(String userId, String postId) async{
    try {

      await client
          .from('notifications')
          .delete()
          .eq('sender_id', userId)
          .eq('post_id', postId)
          .eq('type', NotificationType.likePost.name);
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
}
