import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_authentication_repository.dart';

class ResendOtpEmailUseCase extends BaseUseCase<void,String,NoParameters>{
  final BaseAuthenticationRepository baseAuthenticationRepository;
  ResendOtpEmailUseCase(this.baseAuthenticationRepository);
  @override
  Future<Either<Failure,void>>call(String email,NoParameters noParameter)async {
    return await baseAuthenticationRepository.resendOtpEmailAuthentication(email);
  }
}