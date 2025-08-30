import 'package:hive/hive.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';


part 'tag_search_model.g.dart';
@HiveType(typeId: 2)
class TagSearchModel extends TagSearchEntities {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<String> postsId;

  const TagSearchModel({
    required this.id,
    required this.name,
    required this.postsId,
  }) : super(
    id: id,
    name: name,
    postsId: postsId,
  );

  factory TagSearchModel.fromJson(Map<String, dynamic> json) {
    final postTags = json['post_tags'] as List<dynamic>? ?? [];

    final postIds = postTags
        .map((e) => e['post_id'] as String)
        .where((id) => id.isNotEmpty)
        .toList();

    return TagSearchModel(
      id: json['id'],
      name: json['name'],
      postsId: postIds,
    );
  }

  factory TagSearchModel.fromEntity(TagSearchEntities tag) {
    return TagSearchModel(
      id: tag.id,
      name: tag.name,
      postsId: tag.postsId,
    );
  }

  TagSearchEntities toEntity() => TagSearchEntities(id: id,name: name,postsId: postsId);

}
