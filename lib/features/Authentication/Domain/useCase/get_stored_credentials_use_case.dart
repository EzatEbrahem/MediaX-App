import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';

import '../../../../core/usecase/base_usecase.dart';
import '../entities/finger_print_authentication.dart';
import '../repository/base_authentication_repository.dart';

class GetStoredCredentialsUseCase extends BaseUseCase<FingerprintAuthEntity, NoParameters,NoParameters> {
  final BaseAuthenticationRepository baseAuthenticationRepository;

  GetStoredCredentialsUseCase(this.baseAuthenticationRepository);

  @override
  Future<Either<Failure, FingerprintAuthEntity>> call(NoParameters params,NoParameters param) {
    return baseAuthenticationRepository.getStoredCredentials();
  }
}