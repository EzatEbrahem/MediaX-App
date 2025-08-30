import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/data/dataSource/comment_like_realtime_datasource.dart';
import 'package:social_app/features/Post/data/dataSource/comment_like_remote_data_source.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import '../../../../core/error/exceptions.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';

class CommentLikeRepository extends BaseCommentLikeRepository{
  final BaseCommentLikeRemoteDataSource baseCommentLikeRemoteDataSource;
  CommentLikeRepository(this.baseCommentLikeRemoteDataSource);
  @override
  Future<Either<Failure, List<UserData>>> getCommentLikes(String commentId) async {
    try{
      final result=await baseCommentLikeRemoteDataSource.getCommentLikes(commentId);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> likeComment(String commentId, String userId) async {
    try{
      final result=await baseCommentLikeRemoteDataSource.likeComment(commentId, userId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> unlikeComment(String commentId, String userId) async {
    try{
      final result=await baseCommentLikeRemoteDataSource.unlikeComment(commentId, userId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, bool>> isUserLikedComment(String commentId, String userId)async {
    try{
      final result=await baseCommentLikeRemoteDataSource.isUserLikedComment(commentId, userId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> startListeningToCommentLikes(String commentId, CommentLikeChangeCallback onChange)async {
    try {
      if (baseCommentLikeRemoteDataSource is CommentLikeRemoteDataSource) {
        await (baseCommentLikeRemoteDataSource as CommentLikeRemoteDataSource)
            .commentLikeRealtimeService
            .loadInitialCommentLikes(commentId,onChange);
      }
      await baseCommentLikeRemoteDataSource.listenToCommentLikesChanges(commentId,onChange);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    } catch (e) {
      return const Left(ServerFailure("Something went wrong"));
    }
  }

  @override
  Future<Either<Failure, void>> stopListeningToCommentLikes(String commentId) async {
    try{
      final result= await baseCommentLikeRemoteDataSource.cancelCommentLikeSubscription(commentId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

}