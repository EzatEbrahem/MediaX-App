import 'package:dartz/dartz.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Post/data/dataSource/like_realtime_datasource.dart';

import '../../../../core/error/failure.dart';

abstract class BaseLikeRepository {
  Future<Either<Failure,void>> likePost(String postId, String userId);
  Future<Either<Failure,void>> unlikePost(String postId, String userId);
  Future<Either<Failure,List<UserData>>> getUsersLike(String postId);
  Future<Either<Failure,bool>> isPostLiked(String postId, String userId);
  Future<Either<Failure, void>> startListeningToLikes(String postId, LikeChangeCallback onChange);
  Future<Either<Failure,void>> stopListeningToLikes(String postId);

}