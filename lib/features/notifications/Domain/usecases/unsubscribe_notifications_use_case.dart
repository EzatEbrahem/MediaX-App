import 'package:dartz/dartz.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';

class UnsubscribeNotificationsUseCase extends BaseUseCase<void,NoParameters,NoParameters>{
  final BaseNotificationRepository baseNotificationRepository;
  UnsubscribeNotificationsUseCase(this.baseNotificationRepository);
  @override
  Future<Either<Failure, void>> call(NoParameters , NoParameters noParameter) async {
    return await baseNotificationRepository.unsubscribeFromNotifications();
  }

}