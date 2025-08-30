import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/exceptions.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/notifications/Data/dataSource/notification_real_time_service.dart';
import 'package:social_app/features/notifications/Data/dataSource/notification_remote_data_source.dart';
import 'package:social_app/features/notifications/Data/models/notification_model.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';

import '../../Domain/entities/notification_entity.dart';

class NotificationRepository implements BaseNotificationRepository {
  final BaseNotificationRemoteDataSource baseNotificationRemoteDataSource;

  NotificationRepository(this.baseNotificationRemoteDataSource);

  @override
  Future<Either<Failure,void>> sendNotification(NotificationEntity notification) async {
    try{
      final result=await baseNotificationRemoteDataSource.sendNotification(NotificationModel.fromEntity(notification));
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure,List<NotificationEntity>>> getNotifications(String userId)async {
    try{
    final result=await baseNotificationRemoteDataSource.getUserNotifications(userId);
    final result2=result.map((e)=>e.toEntity()).toList();
    return Right(result2);
  }on ServerException catch(e){
    return Left(ServerFailure(e.errorMessageModel.statusMessage));
  }
  }

  @override
  Future<Either<Failure,void>> markAsRead(String notificationId) async{
    try{
      final result=await baseNotificationRemoteDataSource.markAsRead(notificationId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> loadInitialNotifications(String userId, NotificationChangeCallback callback)async {
    try{
      final result=await baseNotificationRemoteDataSource.loadInitialNotifications(userId,callback);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }

  }

  @override
  Future<Either<Failure, void>> subscribeToNotifications(String userId, NotificationChangeCallback callback)async {
    try{
      final result=await baseNotificationRemoteDataSource.subscribeToNotifications(userId,callback);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> unsubscribeFromNotifications()async {
    try{
      final result=await baseNotificationRemoteDataSource.unsubscribeFromNotifications();
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotifications(String userId, String postId) async{
    try{
      final result=await baseNotificationRemoteDataSource.deleteNotifications(userId, postId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
}
