
import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../entities/reset_password_code_entities.dart';
import '../repository/base_authentication_repository.dart';

class ForgetPasswordUseCase extends BaseUseCase<ResetPasswordCode,String,NoParameters>{
  final BaseAuthenticationRepository baseAuthenticationRepository;
  ForgetPasswordUseCase(this.baseAuthenticationRepository);
   @override
  Future<Either<Failure,ResetPasswordCode>>call(String email,NoParameters noParameter)async {
   return await baseAuthenticationRepository.forgetPasswordAuthentication(email);
  }
}