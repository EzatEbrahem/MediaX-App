import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_authentication_repository.dart';

class AuthenticateWithBiometricsUseCase extends BaseUseCase<bool, NoParameters,NoParameters> {
  final BaseAuthenticationRepository baseAuthenticationRepository;

  AuthenticateWithBiometricsUseCase(this.baseAuthenticationRepository);

  @override
  Future<Either<Failure, bool>> call(NoParameters params,NoParameters param) {
    return baseAuthenticationRepository.authenticateWithBiometrics();
  }
}