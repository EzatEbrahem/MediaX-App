import 'package:dartz/dartz.dart';
import 'package:social_app/features/notifications/Domain/entities/notification_entity.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetNotificationUseCase extends BaseUseCase<List<NotificationEntity>,String,NoParameters>{
  final BaseNotificationRepository baseNotificationRepository;
  GetNotificationUseCase(this.baseNotificationRepository);
  @override
  Future<Either<Failure, List<NotificationEntity>>> call(String userId , NoParameter) async {

    return await baseNotificationRepository.getNotifications(userId);

  }

}