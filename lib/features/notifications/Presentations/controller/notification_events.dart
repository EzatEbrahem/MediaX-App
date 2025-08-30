import 'package:equatable/equatable.dart';
import '../../Data/dataSource/notification_real_time_service.dart';
import '../../Domain/entities/notification_entity.dart';

abstract class NotificationEvents extends Equatable {}

class LoadNotificationsEvent extends NotificationEvents {
  final String userId;
  LoadNotificationsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class SendNotificationEvent extends NotificationEvents {
  final NotificationEntity notification;
  SendNotificationEvent(this.notification);

  @override
  List<Object?> get props => [notification];
}

class MarkAsReadEvent extends NotificationEvents {
  final String notificationId;
  MarkAsReadEvent(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}
class StartNotifications extends NotificationEvents {
  final String userId;

   StartNotifications(this.userId);

  @override
  List<Object?> get props => [userId];
}

class NotificationReceived extends NotificationEvents {
  final List<NotificationEntity> notifications;
  final NotificationRealtimeAction action;

   NotificationReceived(this.notifications, this.action);
  @override
  List<Object?> get props => [notifications, action];
}

class StopNotifications extends NotificationEvents {
  @override
  List<Object?> get props => [];
}
