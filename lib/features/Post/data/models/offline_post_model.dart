import 'package:hive/hive.dart';
import 'package:social_app/features/Authentication/Data/models/user_model.dart';
import 'package:social_app/features/Post/domain/entities/offline_post.dart';

part 'offline_post_model.g.dart';

@HiveType(typeId: 5)
class OfflinePostModel extends OfflinePost {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String? content;
  @HiveField(3)
  final String? imageUrl;
  @HiveField(4)
  final DateTime createdAt;
  @HiveField(5)
  final int likesCount;
  @HiveField(6)
  final int commentsCount;
  @HiveField(7)
  final UserDataModel? user;

  const OfflinePostModel(
      {
      required this.user,
    required this.id,
    required this.content,
    required this.userId,
    required this.likesCount,
    required this.commentsCount,
    required this.imageUrl,
    required this.createdAt,
  }):super(
    id: id,
    userId: userId,
    content: content,
    imageUrl: imageUrl,
    likesCount: likesCount,
    commentsCount: commentsCount,
    createdAt: createdAt,
    user: user,
  );

  factory OfflinePostModel.fromEntity(OfflinePost post) {
    return OfflinePostModel(
      id: post.id,
      content: post.content,
      userId: post.userId,
      likesCount: post.likesCount,
      commentsCount: post.commentsCount,
      user: post.user != null ? UserDataModel.fromEntity(post.user!) : null,
      createdAt: post.createdAt,
      imageUrl: post.imageUrl
    );
  }

  OfflinePost toEntity() {
    return OfflinePost(
      id: id,
      content: content,
      userId: userId,
      likesCount: likesCount,
      commentsCount: commentsCount,
      user:user?.toEntity(),
      createdAt:createdAt ,
      imageUrl: imageUrl
    );
  }
}
