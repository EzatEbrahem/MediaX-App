import 'package:dartz/dartz.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';

class DeleteNotificationUseCase extends BaseUseCase<void,String ,String>{
  final BaseNotificationRepository baseNotificationRepository;
  DeleteNotificationUseCase(this.baseNotificationRepository);
  @override
  Future<Either<Failure, void>> call(String userId , String postId) async {

    return await baseNotificationRepository.deleteNotifications(userId,postId);

  }

}