import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../Data/dataSource/notification_real_time_service.dart';
import '../entities/notification_entity.dart';

abstract class BaseNotificationRepository {
  Future<Either<Failure, void>> sendNotification(NotificationEntity notification);
  Future<Either<Failure,List<NotificationEntity>>> getNotifications(String userId);
  Future<Either<Failure,void>> deleteNotifications(String userId,String postId);
  Future<Either<Failure,void>> markAsRead(String notificationId);
  Future<Either<Failure,void>> loadInitialNotifications(String userId, NotificationChangeCallback callback);
  Future<Either<Failure,void>> subscribeToNotifications(String userId, NotificationChangeCallback callback);
  Future<Either<Failure,void>> unsubscribeFromNotifications();
}
