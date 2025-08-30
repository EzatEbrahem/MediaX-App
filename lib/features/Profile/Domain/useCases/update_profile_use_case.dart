import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

class UpdateProfileUseCase extends BaseUseCase<void,UpdateUserDataParameters,NoParameters>{
  final BaseProfileRepository baseProfileRepository;
  UpdateProfileUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, void>> call(UpdateUserDataParameters updateUserParameter, NoParameters) {
    return baseProfileRepository.updateUserData(updateUserParameter);
  }

}