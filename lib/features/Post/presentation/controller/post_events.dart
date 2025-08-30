import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';

import '../../data/dataSource/comment_like_realtime_datasource.dart';
import '../../data/dataSource/like_realtime_datasource.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/post.dart';
import '../../data/dataSource/post_real_time_service.dart';

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object?> get props => [];
}
class SelectImageForPostEvent extends PostEvent {
  const SelectImageForPostEvent();

  @override
  List<Object?> get props => [];
}
class RemoveImageForPostEvent extends PostEvent {
  const RemoveImageForPostEvent();

  @override
  List<Object?> get props => [];
}
class EditPostEvent extends PostEvent {
  final String postId;
  final String content;

  const EditPostEvent({
    required this.postId,
    required this.content,
  });
  @override
  List<Object?> get props => [postId,content];
}
class AddPostEvent extends PostEvent {
  final String content;
  final File? postImage;

  const AddPostEvent(this.content,this.postImage);

  @override
  List<Object?> get props => [content,postImage];
}
class DeletePostEvent extends PostEvent {
  final String postId;

  const DeletePostEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}
class GetPostsByUserEvent extends PostEvent {
  final String userId;

  const GetPostsByUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class GetPostsProfileEvent extends PostEvent {
  final String userId;

  const GetPostsProfileEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
class StartFeedRealtimeEvent extends PostEvent {}
class StopFeedRealtimeEvent extends PostEvent {}
class PostChangedEvent extends PostEvent {
  final Post post;
  final PostRealtimeAction action;
  const PostChangedEvent(this.post, this.action);

  @override
  List<Object?> get props => [post, action];
}
class UpdatePostTimesEvent extends PostEvent {
  final Map<String, String> postTimes;

  const UpdatePostTimesEvent(this.postTimes);

  @override
  List<Object?> get props => [postTimes];
}
class LikePostEvent extends PostEvent {
  final Post post;
  final String userId;
  final UserData user;

  const LikePostEvent(this.post, this.userId, this.user);
  @override
  List<Object?> get props => [post,userId,user];
}

class UnlikePostEvent extends PostEvent {
  final Post post;
  final String userId;
  final UserData user;

  const UnlikePostEvent({required this.post, required this.userId, required this.user});
  @override
  List<Object?> get props => [post,userId,user];
}

class GetLikesEvent extends PostEvent {
  final String postId;

  const GetLikesEvent(this.postId);
  @override
  List<Object?> get props => [postId];
}
class IsUserLikePostEvent extends PostEvent {
  final String postId;
  final String userId;

  const IsUserLikePostEvent(this.postId, this.userId);
  @override
  List<Object?> get props => [postId,userId];
}
class StartLikeRealtimeEvent extends PostEvent {
  final String postId;
  final UserData currentUser;

  const StartLikeRealtimeEvent(this.postId, this.currentUser);
  @override
  List<Object?> get props => [postId,currentUser];
}
class UpdateLikesFromRealtimeEvent extends PostEvent {
  final String postId;
  final List<UserData> likes;
  final UserData currentUser;
  final LikeRealtimeAction action;


  const UpdateLikesFromRealtimeEvent({required this.action, required this.currentUser, required this.postId, required this.likes});
  @override
  List<Object?> get props => [postId,likes,currentUser,action];
}
class StopListeningToLikesEvent extends PostEvent {
  final String postId;
  const StopListeningToLikesEvent(this.postId);
  @override
  List<Object?> get props => [postId,];
}
class AddCommentToPostEvent extends PostEvent{
  final String postId;
  final String comment;
  final String? commentParentId;
 const AddCommentToPostEvent(this.postId,this.comment, {
    this.commentParentId,
  });
  @override
  List<Object?> get props => [postId,comment,commentParentId];
}
class GetCommentsFromPostEvent extends PostEvent{
  final String postId;
  const GetCommentsFromPostEvent(this.postId);
  @override
  List<Object?> get props => [postId,];
}class SetReplyToEvent extends PostEvent {
  final Comment? comment;
  const SetReplyToEvent(this.comment);
  @override
  List<Object?> get props => [comment];
}
class ToggleCommentRepliesVisibilityEvent extends PostEvent {
  final String commentId;
  const ToggleCommentRepliesVisibilityEvent(this.commentId);
}
class LikeCommentEvent extends PostEvent {
  final String commentId;
  final String userId;
  final UserData user;

  const LikeCommentEvent(this.commentId, this.userId, this.user);

  @override
  List<Object?> get props => [commentId, userId,user];
}

class UnlikeCommentEvent extends PostEvent {
  final String commentId;
  final String userId;
  final UserData user;

  const UnlikeCommentEvent(this.commentId, this.userId, this.user);

  @override
  List<Object?> get props => [commentId, userId,user];
}

class GetCommentLikesEvent extends PostEvent {
  final String commentId;

  const GetCommentLikesEvent(this.commentId);

  @override
  List<Object?> get props => [commentId];
}

class IsUserLikedCommentEvent extends PostEvent {
  final String commentId;
  final String userId;

  const IsUserLikedCommentEvent(this.commentId, this.userId);

  @override
  List<Object?> get props => [commentId, userId];
}
class StartCommentLikeRealtimeEvent extends PostEvent {
  final String commentId;
  final UserData currentUser;

  const StartCommentLikeRealtimeEvent(this.commentId, this.currentUser);
  @override
  List<Object?> get props => [commentId,currentUser];
}
class UpdateCommentLikesFromRealtimeEvent extends PostEvent {
  final String commentId;
  final List<UserData> likes;
  final UserData currentUser;
  final CommentLikeRealtimeAction action;


  const UpdateCommentLikesFromRealtimeEvent({required this.action, required this.currentUser, required this.commentId, required this.likes});
  @override
  List<Object?> get props => [commentId,likes,currentUser,action];
}
class StopListeningToCommentLikesEvent extends PostEvent {
  final String commentId;
  const StopListeningToCommentLikesEvent(this.commentId);
  @override
  List<Object?> get props => [commentId,];
}

class GetPostsByTagIdEvent extends PostEvent {
  final String tagId;
  const GetPostsByTagIdEvent(this.tagId);
  @override
  List<Object?> get props => [tagId,];
}


class GetTagIdByNameEvent extends PostEvent {
  final String tag;
  const GetTagIdByNameEvent(this.tag);
  @override
  List<Object?> get props => [tag];
}

class ClearViewPostsTagEvent extends PostEvent {
  @override
  List<Object?> get props => [];
}



