import 'package:dartz/dartz.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';

class MarksNotificationAsReadUseCase extends BaseUseCase<void,String,NoParameters>{
  final BaseNotificationRepository baseNotificationRepository;
  MarksNotificationAsReadUseCase(this.baseNotificationRepository);
  @override
  Future<Either<Failure, void>> call(String notificationId , NoParameter) async {
    return await baseNotificationRepository.markAsRead(notificationId);
  }

}