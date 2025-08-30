import 'package:social_app/features/Search/domain/entities/post_search_entities.dart';

import '../../../Authentication/Data/models/user_model.dart';
import '../../../Post/domain/entities/post.dart';

class PostSearchModel extends PostSearchEntities {
  const PostSearchModel({
    required super.id,
    required super.userId,
    super.content,
    super.imageUrl,
    required super.createdAt,
    UserDataModel? user,
  }) : super(user: user);


  factory PostSearchModel.fromJson(Map<String, dynamic> map) {
    return PostSearchModel(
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

  factory PostSearchModel.fromEntity(PostSearchEntities post) => PostSearchModel(
    id: post.id,
    userId: post.userId,
    content: post.content,
    imageUrl: post.imageUrl,
    createdAt: post.createdAt,
    user: post.user != null ? UserDataModel.fromEntity(post.user!) : UserDataModel.empty(),
  );

  PostSearchEntities toEntity() => PostSearchEntities(
    id: id,
    userId: userId,
    content: content,
    imageUrl: imageUrl,
    createdAt: createdAt,
    user: user,
  );
 static Post toPostEntity(PostSearchEntities postSearch) => Post(
    id: postSearch.id,
    userId: postSearch.userId,
    content: postSearch.content,
    imageUrl: postSearch.imageUrl,
    createdAt: postSearch.createdAt,
    user: postSearch.user,
  );
}
