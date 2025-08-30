import 'package:equatable/equatable.dart';

class TagSearchEntities extends Equatable {
  final String id;
  final String name;
  final List<String> postsId;

  const TagSearchEntities({
    required this.id,
    required this.name,
    required this.postsId,
  });

  @override
  List<Object?> get props => [id, name, postsId];
}
