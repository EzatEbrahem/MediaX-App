import 'package:dartz/dartz.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../../Data/dataSource/notification_real_time_service.dart';

class SubscribeToNotificationsUseCase extends BaseUseCase<void,String,NotificationChangeCallback>{
  final BaseNotificationRepository baseNotificationRepository;
  SubscribeToNotificationsUseCase(this.baseNotificationRepository);
  @override
  Future<Either<Failure, void>> call(String userId , NotificationChangeCallback onchange) async {
    return await baseNotificationRepository.subscribeToNotifications(userId,onchange);
  }

}