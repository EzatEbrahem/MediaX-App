import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../entities/user_entities.dart';
import '../repository/base_authentication_repository.dart';

class SignUpUseCase extends BaseUseCase<void,UserData,NoParameters>{
final BaseAuthenticationRepository baseAuthenticationRepository;
 SignUpUseCase(this.baseAuthenticationRepository);
@override
Future<Either<Failure,void>>call(UserData userData,NoParameters noParameter)async {
return await baseAuthenticationRepository.signUpAuthentication(userData);
}
}