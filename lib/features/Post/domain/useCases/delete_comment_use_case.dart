import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class DeleteCommentUseCase extends BaseUseCase<void,String,NoParameters> {
  final BaseCommentRepository baseCommentRepository;
  DeleteCommentUseCase(this.baseCommentRepository);
  @override
  Future<Either<Failure, void>> call(String commentId,NoParameters) {
    return baseCommentRepository.deleteComment(commentId);
  }
}