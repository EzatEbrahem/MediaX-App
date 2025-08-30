import 'package:social_app/features/Post/domain/entities/tag.dart';

class TagModel extends Tag {
  const TagModel({
    required super.id,
    required super.name});

  factory TagModel.fromJson(Map<String, dynamic> map) {
    return TagModel(
      id: map['id'],
      name: map['name'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,

    };
  }
  factory TagModel.fromEntity(Tag tag) =>
      TagModel(id: tag.id, name: tag.name);

  Tag toEntity() => Tag(id: id, name: name);

}