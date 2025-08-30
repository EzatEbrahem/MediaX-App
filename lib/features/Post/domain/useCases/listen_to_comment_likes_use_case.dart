import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../../data/dataSource/comment_like_realtime_datasource.dart';

class ListenToCommentLikesUseCase extends BaseUseCase<void,String, CommentLikeChangeCallback > {
  final BaseCommentLikeRepository baseCommentLikeRepository;
  ListenToCommentLikesUseCase(this.baseCommentLikeRepository);
  @override
  Future<Either<Failure, void>> call(String commentId, CommentLikeChangeCallback onChange) {
    return baseCommentLikeRepository.startListeningToCommentLikes(commentId,onChange);
  }
}