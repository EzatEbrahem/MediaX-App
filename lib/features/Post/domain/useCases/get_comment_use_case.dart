import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/entities/comment.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetCommentUseCase extends BaseUseCase<List<Comment>,String,NoParameters> {
  final BaseCommentRepository baseCommentRepository;
  GetCommentUseCase(this.baseCommentRepository);
  @override
  Future<Either<Failure, List<Comment>>> call(String postId,NoParameters) {
    return baseCommentRepository.getComments(postId);
  }
}