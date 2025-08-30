import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/comment.dart';

abstract class BaseCommentRepository {
  Future<Either<Failure,List<Comment>>> getComments(String postId);
  Future<Either<Failure,Comment>>addComment(CommentParameters commentParameter);
  Future<Either<Failure,void>> deleteComment(String commentId);
}
class CommentParameters{
  final String postId;
  final String comment;
  final String? commentParentId;

  CommentParameters({ required this.postId, required this.comment, this.commentParentId});
}