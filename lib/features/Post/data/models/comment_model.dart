import 'package:social_app/features/Post/domain/entities/comment.dart';

import '../../../Authentication/Data/models/user_model.dart';


class CommentModel extends Comment {
  const CommentModel({
    required super.id,
    required super.postId,
    required super.userId,
    required super.content,
    super.parentCommentId,
    required super.createdAt,
    super.user,
  });

  factory CommentModel.fromJson(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'],
      postId: map['post_id'],
      userId: map['user_id'],
      content: map['content'],
      parentCommentId: map['parent_comment_id'],
      createdAt: DateTime.parse(map['created_at']),
      user:map['users'] != null
          ? UserDataModel.fromJson(map['users'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'post_id': postId,
      'user_id': userId,
      'content':content,
      'parent_comment_id':parentCommentId,
    };
  }
  factory CommentModel.fromEntity(Comment comment) =>
      CommentModel(id: comment.id, content: comment.content,postId:comment.postId ,userId:comment.userId ,createdAt:comment.createdAt );

  Comment toEntity() => Comment(id: id, content: content, postId: postId, userId: userId,parentCommentId: parentCommentId,user: user, createdAt: createdAt);


}