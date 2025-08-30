import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

class GetFriendsUseCase extends BaseUseCase<List<FriendShipEntity>,String,NoParameters>{
  final BaseProfileRepository baseProfileRepository;
  GetFriendsUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, List<FriendShipEntity>>> call(String userId , NoParameters ) {
    return baseProfileRepository.getFriends(userId);
  }

}