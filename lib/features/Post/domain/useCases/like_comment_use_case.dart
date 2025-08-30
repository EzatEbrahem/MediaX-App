import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class LikeCommentUseCase extends BaseUseCase<void,String,String> {
  final BaseCommentLikeRepository baseCommentLikeRepository;
  LikeCommentUseCase(this.baseCommentLikeRepository);
  @override
  Future<Either<Failure, void>> call(String commentId,String userId) {
    return baseCommentLikeRepository.likeComment(commentId, userId);
  }
}