
import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class IsUserLikePostUseCase extends BaseUseCase<bool,String,String> {
  final BaseLikeRepository baseLikeRepository;
  IsUserLikePostUseCase(this.baseLikeRepository);
  @override
  Future<Either<Failure, bool>> call(String postId,String userId) {
    return baseLikeRepository.isPostLiked(postId, userId);
  }
}