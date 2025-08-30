import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/exceptions.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/data/dataSource/comment_remote_data_source.dart';
import 'package:social_app/features/Post/domain/entities/comment.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_repository.dart';

class CommentRepository extends BaseCommentRepository{
  final BaseCommentRemoteDataSource baseCommentRemoteDataSource;
  CommentRepository(this.baseCommentRemoteDataSource);

  @override
  Future<Either<Failure, Comment>> addComment(CommentParameters commentParameter) async {
    try{
      final result=await baseCommentRemoteDataSource.addComment(commentParameter);
      return Right(result.toEntity());
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> deleteComment(String commentId) async {
    try{
      final result=await baseCommentRemoteDataSource.deleteComment(commentId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<Comment>>> getComments(String postId) async {
    try{
      final result=await baseCommentRemoteDataSource.getComments(postId);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

}