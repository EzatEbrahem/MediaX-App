import 'package:social_app/features/Post/domain/entities/comment_like.dart';


class CommentLikeModel extends CommentLike {
  const CommentLikeModel({
    required super.id,
  required super.commentId,
  required super.userId,
  required super.createdAt});

  factory CommentLikeModel.fromJson(Map<String, dynamic> map) {
    return CommentLikeModel(
      id: map['id'],
      commentId: map['comment_id'],
      userId: map['user_id'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'comment_id': commentId,
      'user_id': userId,
    };
  }
  factory CommentLikeModel.fromEntity(CommentLike commentLike) =>
      CommentLikeModel(id: commentLike.id, commentId: commentLike.commentId, userId: commentLike.userId, createdAt: commentLike.createdAt);

  CommentLike toEntity() => CommentLike(id: id, commentId: commentId, userId: userId, createdAt: createdAt);

}