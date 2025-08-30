import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

class RespondToFollowRequestUseCase extends BaseUseCase<void,String,FollowRequestType>{
  final BaseProfileRepository baseProfileRepository;
  RespondToFollowRequestUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, void>> call(String requestId , FollowRequestType followRequestType ) {
    return baseProfileRepository.respondToFollowRequest(requestId,followRequestType);
  }

}