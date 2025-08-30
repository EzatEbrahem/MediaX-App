import 'package:social_app/features/Post/domain/entities/share.dart';

class ShareModel extends Share {
  const ShareModel({
    required super.id,
    required super.postId,
    required super.userId,
    required super.createdAt});

  factory ShareModel.fromJson(Map<String, dynamic> map) {
    return ShareModel(
      id: map['id'],
      postId: map['post_id'],
      userId: map['user_id'],
      createdAt: DateTime.parse(map['created_at']),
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
  factory ShareModel.fromEntity(Share share) =>
      ShareModel(id: share.id, postId: share.postId, userId: share.userId, createdAt: share.createdAt);

  Share toEntity() => Share(id: id, postId: postId, userId: userId, createdAt: createdAt);
}