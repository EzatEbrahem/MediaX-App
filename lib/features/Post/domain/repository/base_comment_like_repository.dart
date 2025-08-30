import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../../data/dataSource/comment_like_realtime_datasource.dart';

abstract class BaseCommentLikeRepository {
  Future<Either<Failure,void>> likeComment(String commentId, String userId);
  Future<Either<Failure,void>> unlikeComment(String commentId, String userId);
  Future<Either<Failure,List<UserData>>> getCommentLikes(String commentId);
  Future<Either<Failure,bool>> isUserLikedComment(String commentId, String userId);
  Future<Either<Failure, void>> startListeningToCommentLikes(String commentId, CommentLikeChangeCallback onChange);
  Future<Either<Failure,void>> stopListeningToCommentLikes(String commentId);
}