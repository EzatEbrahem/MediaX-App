import 'package:equatable/equatable.dart';

import '../../../../core/utils/enums.dart';
import '../../Domain/entities/notification_entity.dart';

class NotificationState extends Equatable {
  final List<NotificationEntity> notifications;
  final NotificationStatus notificationStatus;
  final String error;
  final int unreadCount;


  const NotificationState({
    this.notifications = const [],
    this.notificationStatus = NotificationStatus.initial,
    this.error='',
    this.unreadCount=0,
  });

  NotificationState copyWith({
    List<NotificationEntity>? notifications,
    NotificationStatus? notificationStatus,
    String? error,
     int? unreadCount,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      notificationStatus: notificationStatus ?? this.notificationStatus,
      error: error??this.error,
      unreadCount: unreadCount??this.unreadCount,
    );
  }

  @override
  List<Object?> get props => [notifications, notificationStatus, error,unreadCount];
}
