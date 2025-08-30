import 'package:social_app/features/Post/domain/entities/offline_post.dart';

import '../../../Authentication/Data/models/user_model.dart';
import '../../domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.userId,
    super.content,
    super.imageUrl,
    required super.createdAt,
    UserDataModel? user,
  }) : super(user: user);


  factory PostModel.fromJson(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'],
      userId: map['user_id']??'',
      content: map['content']??'',
      imageUrl: map['image_url']??'',
      createdAt: map['created_at'] != null && map['created_at'].toString().isNotEmpty
          ? DateTime.tryParse(map['created_at']) ?? DateTime.now()
          : DateTime.now(),
      user: map['users'] != null ? UserDataModel.fromJson(map['users']) : UserDataModel.empty(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'content': content,
      'image_url': imageUrl,
    };
  }

  factory PostModel.fromEntity(Post post) => PostModel(
    id: post.id,
    userId: post.userId,
    content: post.content,
    imageUrl: post.imageUrl,
    createdAt: post.createdAt,
    user: post.user != null ? UserDataModel.fromEntity(post.user!) : UserDataModel.empty(),
  );

  Post toEntity() => Post(
    id: id,
    userId: userId,
    content: content,
    imageUrl: imageUrl,
    createdAt: createdAt,
    user: user,
  );
  static OfflinePost toPostOfflineEntity(Post post,int likesCount,int commentsCount) => OfflinePost(
    id: post.id,
    userId: post.userId,
    content: post.content,
    imageUrl: post.imageUrl,
    createdAt: post.createdAt,
    user: post.user,
    likesCount:likesCount ,
    commentsCount: commentsCount
  );
  static Post toPostEntity(OfflinePost offlinePost) => Post(
      id: offlinePost.id,
      userId: offlinePost.userId,
      content: offlinePost.content,
      imageUrl: offlinePost.imageUrl,
      createdAt: offlinePost.createdAt,
      user: offlinePost.user,

  );

}
