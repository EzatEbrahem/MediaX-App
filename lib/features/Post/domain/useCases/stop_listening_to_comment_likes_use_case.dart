import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class StopListeningToCommentLikesUseCase extends BaseUseCase<void,String ,NoParameters> {
  final BaseCommentLikeRepository baseCommentLikeRepository;
  StopListeningToCommentLikesUseCase(this.baseCommentLikeRepository);
  @override
  Future<Either<Failure, void>> call(String commentId,NoParameters) {
    return baseCommentLikeRepository.stopListeningToCommentLikes(commentId);
  }
}