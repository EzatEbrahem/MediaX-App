import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';

import '../repository/base_authentication_repository.dart';

class EmailVerifyUseCase extends BaseUseCase<void,EmailVerificationParameters,UserDataParameters>{
  final BaseAuthenticationRepository baseAuthenticationRepository;
  EmailVerifyUseCase(this.baseAuthenticationRepository);
  @override
  Future<Either<Failure,void>>call(EmailVerificationParameters verifyParam,UserDataParameters user)async {
    return await baseAuthenticationRepository.emailVerifyAuthentication(user,verifyParam);
  }
}