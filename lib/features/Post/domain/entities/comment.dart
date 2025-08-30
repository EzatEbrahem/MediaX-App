import 'package:equatable/equatable.dart';

import '../../../Authentication/Domain/entities/user_entities.dart';

class Comment extends Equatable {
  final String id;
  final String postId;
  final String userId;
  final String content;
  final String? parentCommentId;
  final DateTime createdAt;
  final UserData? user;


  const Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.content,
    this.parentCommentId,
    required this.createdAt,
    this.user
  });

  static String getRootParentId(Comment comment, List<Comment>? allComments) {
    if (allComments == null) return comment.id;

    Comment current = comment;
    final visited = <String>{};

    while (current.parentCommentId != null) {
      if (visited.contains(current.id)) break;
      visited.add(current.id);

      final parent = allComments.firstWhere(
            (c) => c.id == current.parentCommentId,
        orElse: () => current,
      );

      if (parent.id == current.id) break;

      current = parent;
    }

    return current.id;
  }


  static UserData? getParentUser(String parentId, List<Comment>? allComments, Comment comment) {
    if (allComments == null) return null;

    final parent = allComments.firstWhere(
          (c) => c.id == parentId,
      orElse: () => comment,
    );

    if (parent.id == comment.id) return null;

    return parent.user;
  }


  @override
  List<Object?> get props => [id,postId,userId,content,parentCommentId,createdAt,user];
}