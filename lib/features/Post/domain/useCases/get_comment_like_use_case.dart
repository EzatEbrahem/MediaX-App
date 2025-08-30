import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetCommentLikeCountUseCase extends BaseUseCase<List<UserData>,String,NoParameters> {
  final BaseCommentLikeRepository baseCommentLikeRepository;
  GetCommentLikeCountUseCase(this.baseCommentLikeRepository);
  @override
  Future<Either<Failure, List<UserData>>> call(String commentId,NoParameters) {
    return baseCommentLikeRepository.getCommentLikes(commentId);
  }
}