import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/data/dataSource/post_remote_data_source.dart';
import 'package:social_app/features/Post/domain/entities/post.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import 'package:social_app/features/Post/data/dataSource/post_real_time_service.dart';

import '../../../../core/error/exceptions.dart';

class PostRepository extends BasePostRepository{
  final BasePostRemoteDataSource basePostRemoteDataSource;

  PostRepository(this.basePostRemoteDataSource);

  @override
  Future<Either<Failure, void>> addPost(String content,File? postImage)async {
    try{
      final result=await basePostRemoteDataSource.addPost(content,postImage);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }


  @override
  Future<Either<Failure, void>> deletePost(String postId)async {
    try{
      final result=await basePostRemoteDataSource.deletePost(postId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getPostsByUser(String userId) async {
    try{
      final result=await basePostRemoteDataSource.getPostsByUser(userId);
      final result2 = result.map((e) => e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
@override
  Future<Either<Failure, void>> startListeningToPosts(
      void Function(Post p1, PostRealtimeAction p2) onChange,
      ) async {
    try {
      if (basePostRemoteDataSource is PostRemoteDataSource) {
        await (basePostRemoteDataSource as PostRemoteDataSource)
            .postRealtimeService
            .loadInitialPosts(onChange);
      }
      await basePostRemoteDataSource.listenToPostsChanges(onChange);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    } catch (e) {
      return const Left(ServerFailure("Something went wrong"));
    }
  }


  @override
  Future<Either<Failure, void>> stopListeningToPosts()async {
    try{
      final result= await basePostRemoteDataSource.cancelPostSubscription();
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> getPostsTagId(String tagId)async {
    try {
      final result = await basePostRemoteDataSource.getPostsTagId(tagId);
      final result2 = result.map((e) => e.toEntity()).toList();
      return Right(result2);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, String>> getTagIdByName(String tag)async {
    try {
      final result = await basePostRemoteDataSource.getTagIdByName(tag);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> editePost(String content, String postId)async {
    try {
      final result = await basePostRemoteDataSource.editePost(content,postId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
}