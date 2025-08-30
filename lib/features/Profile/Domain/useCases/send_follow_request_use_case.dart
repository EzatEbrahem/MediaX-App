import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

class SendFollowRequestUseCase extends BaseUseCase<void,String,String>{
  final BaseProfileRepository baseProfileRepository;
  SendFollowRequestUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, void>> call(String senderId, String receiverId) {
    return baseProfileRepository.sendFollowRequest(senderId,receiverId);
  }

}