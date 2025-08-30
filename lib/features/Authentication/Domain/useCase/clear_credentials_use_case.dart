import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';

import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_authentication_repository.dart';

class ClearCredentialsUseCase extends BaseUseCase<void, NoParameters,NoParameters> {
  final BaseAuthenticationRepository baseAuthenticationRepository;

  ClearCredentialsUseCase(this.baseAuthenticationRepository);

  @override
  Future<Either<Failure, void>> call(NoParameters params,NoParameters param) {
    return baseAuthenticationRepository.clearCredentials();
  }
}