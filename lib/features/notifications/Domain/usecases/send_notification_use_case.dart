import 'package:dartz/dartz.dart';
import 'package:social_app/features/notifications/Domain/entities/notification_entity.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';

class SendNotificationUseCase extends BaseUseCase<void,NotificationEntity,NoParameters>{
  final BaseNotificationRepository baseNotificationRepository;
  SendNotificationUseCase(this.baseNotificationRepository);
  @override
  Future<Either<Failure, void>> call(NotificationEntity notificationEntity , NoParameter) async {

    return await baseNotificationRepository.sendNotification(notificationEntity);

  }

}