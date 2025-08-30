import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Authentication/Data/models/user_model.dart';
import 'package:social_app/features/Post/data/dataSource/like_realtime_datasource.dart';
import 'package:social_app/features/Post/data/dataSource/like_remote_data_source.dart';
import 'package:social_app/features/Post/domain/repository/base_like_repository.dart';
import '../../../../core/error/exceptions.dart';

class LikeRepository extends BaseLikeRepository{
  final BaseLikeRemoteDataSource baseLikeRemoteDataSource;
  LikeRepository( this.baseLikeRemoteDataSource,);

  @override
  Future<Either<Failure, List<UserDataModel>>> getUsersLike(String postId)async {
    try{
      final result= await baseLikeRemoteDataSource.getUsersLike(postId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, bool>> isPostLiked(String postId, String userId)async {
    try{
      final result= await baseLikeRemoteDataSource.isPostLiked(postId, userId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> likePost(String postId, String userId) async{
    try{
      final result= await baseLikeRemoteDataSource.likePost(postId, userId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> unlikePost(String postId, String userId)async {
    try{
      final result= await baseLikeRemoteDataSource.unlikePost(postId, userId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
}

  @override
  Future<Either<Failure, void>> startListeningToLikes(String postId, LikeChangeCallback  onChange) async {
    try {
      if (baseLikeRemoteDataSource is LikeRemoteDataSource) {
        await (baseLikeRemoteDataSource as LikeRemoteDataSource)
            .likeRealtimeService
            .loadInitialLikes(postId,onChange);
      }
      await baseLikeRemoteDataSource.listenToLikesChanges(postId,onChange);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    } catch (e) {
      return const Left(ServerFailure("Something went wrong"));
    }
  }

  @override
  Future<Either<Failure, void>> stopListeningToLikes(String postId)async {
    try{
      final result= await baseLikeRemoteDataSource.cancelLikeSubscription(postId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
}