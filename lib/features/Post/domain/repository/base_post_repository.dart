import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';

import '../../data/dataSource/post_real_time_service.dart';
import '../entities/post.dart';

abstract class BasePostRepository {
  Future<Either<Failure,void>> addPost(String content,File? postImage);
  Future<Either<Failure,void>> deletePost(String postId);
  Future<Either<Failure,void>> editePost(String content,String postId);
  Future<Either<Failure,List<Post>>> getPostsByUser(String userId);
  Future<Either<Failure,List<Post>>> getPostsTagId(String tagId);
  Future<Either<Failure,String>> getTagIdByName(String tag);
  Future<Either<Failure, void>> startListeningToPosts( Function(Post post, PostRealtimeAction action) onChange,);
  Future<Either<Failure,void>> stopListeningToPosts();
}
