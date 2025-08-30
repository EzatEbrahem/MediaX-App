
import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class IsUserLikeCommentUseCase extends BaseUseCase<bool,String,String> {
  final BaseCommentLikeRepository baseCommentLikeRepository;
  IsUserLikeCommentUseCase(this.baseCommentLikeRepository);
  @override
  Future<Either<Failure, bool>> call(String postId,String userId) {
    return baseCommentLikeRepository.isUserLikedComment(postId, userId);
  }
}