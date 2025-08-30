import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../entities/user_entities.dart';
import '../repository/base_authentication_repository.dart';

class GetUserDataUseCase extends BaseUseCase<UserData,NoParameters,NoParameters>{
  final BaseAuthenticationRepository baseAuthenticationRepository;
  GetUserDataUseCase(this.baseAuthenticationRepository);
  @override
  Future<Either<Failure, UserData>> call(NoParameters parameter,NoParameters noParameter) async {
  
   return await baseAuthenticationRepository.getUserData();

  }

}