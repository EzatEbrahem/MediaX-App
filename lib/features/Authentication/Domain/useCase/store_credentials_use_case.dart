import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../entities/finger_print_authentication.dart';
import '../repository/base_authentication_repository.dart';

class StoreCredentialsUseCase extends BaseUseCase<void, FingerprintAuthEntity,NoParameters> {
  final BaseAuthenticationRepository baseAuthenticationRepository;

  StoreCredentialsUseCase(this.baseAuthenticationRepository);

  @override
  Future<Either<Failure, void>> call(FingerprintAuthEntity params,NoParameters param) {
    return baseAuthenticationRepository.storeCredentials(params);
  }
}
