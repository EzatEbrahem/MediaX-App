import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_authentication_repository.dart';

class VerifyResetPasswordUseCase extends BaseUseCase<void,ResetPasswordVerificationParameters,NoParameters>{
  final BaseAuthenticationRepository baseAuthenticationRepository;
  VerifyResetPasswordUseCase(this.baseAuthenticationRepository);
   @override
  Future<Either<Failure,void>>call(ResetPasswordVerificationParameters parameter,NoParameters noParameter)async {
   return await baseAuthenticationRepository.verifyResetPasswordAuthentication(parameter);
  }
}