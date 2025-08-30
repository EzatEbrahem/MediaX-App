import 'package:equatable/equatable.dart';

import '../../../Authentication/Domain/entities/user_entities.dart';

class OfflinePost extends Equatable {
  final String id;
  final String userId;
  final String? content;
  final String? imageUrl;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final UserData? user;

  const OfflinePost({
    required this.likesCount,
    required this.commentsCount,
    required this.id,
    required this.userId,
    this.content,
    this.imageUrl,
    required this.createdAt,
    this.user,
  });

  @override
  List<Object?> get props => [id, userId, content, imageUrl, createdAt, user,likesCount,commentsCount];
}
