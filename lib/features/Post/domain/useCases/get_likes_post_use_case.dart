import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Post/domain/repository/base_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetLikesPostUseCase extends BaseUseCase<List<UserData>,String,NoParameters> {
  final BaseLikeRepository baseLikeRepository;
  GetLikesPostUseCase(this.baseLikeRepository);
  @override
  Future<Either<Failure, List<UserData>>> call(String postId,NoParameters) {
    return baseLikeRepository.getUsersLike(postId);
  }
}