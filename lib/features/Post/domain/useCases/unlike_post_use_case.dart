
import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class UnlikePostUseCase extends BaseUseCase<void,String,String> {
  final BaseLikeRepository baseLikeRepository;
  UnlikePostUseCase(this.baseLikeRepository);
  @override
  Future<Either<Failure, void>> call(String postId,String userId) {
    return baseLikeRepository.unlikePost(postId, userId);
  }
}