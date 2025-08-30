import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/entities/comment.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class AddCommentUseCase extends BaseUseCase<Comment,CommentParameters ,NoParameters> {
  final BaseCommentRepository baseCommentRepository;
  AddCommentUseCase(this.baseCommentRepository);

  @override
  Future<Either<Failure, Comment>> call(CommentParameters commentParameter,NoParameters) {
    return baseCommentRepository.addComment(commentParameter);
  }
}