import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class UnlikeCommentUseCase extends BaseUseCase<void,String,String> {
  final BaseCommentLikeRepository baseCommentLikeRepository;
  UnlikeCommentUseCase(this.baseCommentLikeRepository);
  @override
  Future<Either<Failure, void>> call(String commentId,String userId) {
    return baseCommentLikeRepository.unlikeComment(commentId, userId);
  }
}