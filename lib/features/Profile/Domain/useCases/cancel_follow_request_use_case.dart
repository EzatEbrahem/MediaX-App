import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

class CancelFollowRequestUseCase extends BaseUseCase<void,String,NoParameters>{
  final BaseProfileRepository baseProfileRepository;
  CancelFollowRequestUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, void>> call(String requestId , NoParameters ) {
    return baseProfileRepository.cancelFollowRequest(requestId);
  }

}