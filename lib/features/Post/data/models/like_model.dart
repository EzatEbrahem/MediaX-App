import 'package:social_app/features/Post/domain/entities/like.dart';


class LikeModel extends Like {
  const LikeModel({
    required super.id,
    required super.postId,
    required super.userId,
    required super.createdAt});

  factory LikeModel.fromJson(Map<String, dynamic> map) {
    return LikeModel(
      id: map['id']??'',
      postId: map['post_id']??'',
      userId: map['user_id']??'',
      createdAt:  DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'post_id': postId,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
  factory LikeModel.fromEntity(Like like) =>
LikeModel(id: like.id, postId: like.postId, userId: like.userId, createdAt: like.createdAt);

  Like toEntity() => Like(id: id, postId: postId, userId: userId, createdAt: createdAt);

}