import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

class UnSubscribeFromAllUseCase extends BaseUseCase<void,NoParameters,NoParameters>{
  final BaseProfileRepository baseProfileRepository;
  UnSubscribeFromAllUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure,void>> call(NoParameters,NoParameters noParam) {
    return baseProfileRepository.unsubscribeFromFollowRequests();
  }

}