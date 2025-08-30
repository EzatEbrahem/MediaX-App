import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Post/domain/entities/post.dart';

import '../../../../core/utils/enums.dart';
import '../../domain/entities/comment.dart';

class PostState extends Equatable {
  final File? selectedPostImage;
  final ImagePostStates imagePostStates;
  final PostStates postStates;
  final ViewPostStates viewPostStates;
  final List<Post> posts;
  final List<Post> postsProfile;
  final List<Post> postsByTag;
  final String postErrorMessage;
  final bool removeImage;
  final Map<String, String> postTimes;
  final Map<String,List<UserData>> userLikes;
  final Map<String, bool> isLiked;
  final Map<String,List<Comment>> comments;
  final CommentStates commentStates;
   final String commentErrorMessage;
   final Comment? replyTo;
  final Map<String, bool> visibleReplies;
  final Map<String,List<UserData>> userLikesComment;
  final Map<String, bool> isLikedComment;
  final String tagId;
  final bool clearReplyTo;


  const PostState({
    this.postStates = PostStates.initial,
    this.viewPostStates = ViewPostStates.initial,
    this.posts = const [],
    this.postsProfile = const [],
    this.postsByTag = const [],
    this.postErrorMessage = '',
    this.tagId = '',
    this.selectedPostImage ,
    this.imagePostStates=ImagePostStates.initial ,
    this.removeImage=false ,
    this.postTimes = const {},
    this.userLikes = const {},
    this.isLiked = const{},
    this.userLikesComment = const {},
    this.isLikedComment = const{},
    this.comments = const{},
    this.commentStates = CommentStates.initial,
    this.commentErrorMessage ='',
    this.replyTo,
    this.visibleReplies=const{},
    this.clearReplyTo=false,
  });

  PostState copyWith({
    PostStates? postStates,
    ViewPostStates? viewPostStates,
    List<Post>? posts,
    List<Post>? postsProfile,
    List<Post>? postsByTag,
    String? postErrorMessage,
    String? tagId,
     File? selectedPostImage,
     ImagePostStates? imagePostStates,
    bool removeImage = false,
    Map<String, String>? postTimes,
    Map<String,List<UserData>>? userLikes,
    Map<String, bool>? isLiked,
    Map<String,List<UserData>>? userLikesComment,
    Map<String, bool>? isLikedComment,
    Map<String,List<Comment>>? comments,
    CommentStates? commentStates,
    String? commentErrorMessage,
    Comment? replyTo ,
    bool clearReplyTo=false,
    Map<String, bool>? visibleReplies,
  }) {
    return PostState(
      postStates: postStates ?? this.postStates,
      viewPostStates: viewPostStates ?? this.viewPostStates,
      posts: posts ?? this.posts,
      postsProfile: postsProfile ?? this.postsProfile,
      tagId: tagId ?? this.tagId,
      postsByTag: postsByTag ?? this.postsByTag,
      postErrorMessage: postErrorMessage ?? this.postErrorMessage,
      selectedPostImage: removeImage ? null : selectedPostImage ?? this.selectedPostImage,
      imagePostStates: imagePostStates ?? this.imagePostStates,
      postTimes: postTimes ?? this.postTimes,
      userLikes: userLikes ?? this.userLikes,
      isLiked: isLiked ?? this.isLiked,
      userLikesComment: userLikesComment ?? this.userLikesComment,
      isLikedComment: isLikedComment ?? this.isLikedComment,
      comments: comments ?? this.comments,
      commentStates: commentStates ?? this.commentStates,
      commentErrorMessage: commentErrorMessage ?? this.commentErrorMessage,
      replyTo: clearReplyTo ? null : replyTo ?? this.replyTo,
      visibleReplies: visibleReplies??this.visibleReplies,
    );
  }

  @override
  List<Object?> get props => [postsProfile,viewPostStates,tagId,postsByTag,selectedPostImage,imagePostStates,postStates, posts,replyTo,visibleReplies,isLikedComment,userLikesComment,
    postErrorMessage,removeImage,postTimes,userLikes,isLiked,comments,commentStates,commentErrorMessage];
}
