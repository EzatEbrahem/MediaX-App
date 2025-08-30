import 'package:equatable/equatable.dart';

class CommentLike extends Equatable {
  final String id;
  final String commentId;
  final String userId;
  final DateTime createdAt;

  const CommentLike({
    required this.id,
    required this.commentId,
    required this.userId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id,commentId,userId,createdAt];
}