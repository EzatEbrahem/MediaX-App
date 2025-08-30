import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

class UnFriendUseCase extends BaseUseCase<void,String,String>{
  final BaseProfileRepository baseProfileRepository;
  UnFriendUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, void>> call(String user1Id, String user2Id){
    return baseProfileRepository.unfriend(user1Id,user2Id);
  }

}