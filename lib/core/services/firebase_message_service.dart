import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../utils/enums.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (message.data.isNotEmpty) {
    FirebaseMessagingService.showNotification(message);
  }
}
String notificationText(NotificationType type) {
  switch (type) {
    case NotificationType.likePost:
      return 'Liked your post 🤍';
    case NotificationType.commentPost:
      return 'Commented on your post 💬';
    case NotificationType.mention:
      return 'Mentioned you in comment 🔔';
    case NotificationType.likeComment:
      return 'Liked your comment 🤍';
    case NotificationType.followRequest:
      return 'Sent you follow request';
    case NotificationType.followAccepted:
      return 'Started following you';
  }
}
class FirebaseMessagingService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  static Future<void> init() async {
    await _firebaseMessaging.requestPermission();

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.data.isNotEmpty) {
        FirebaseMessagingService.showNotification(message);
      }
    });

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  }

  static Future<void> showNotification(RemoteMessage message) async {
    final data = message.data;
    final title =  data['title'] ?? "No title";
    final body =  data['body'] ?? "No body";

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      visibility: NotificationVisibility.public,
    );

    final details = NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: jsonEncode({
        'postId': data['postId'] ?? '',
        'senderId': data['senderId'] ?? '',
      }),
    );
  }
}
