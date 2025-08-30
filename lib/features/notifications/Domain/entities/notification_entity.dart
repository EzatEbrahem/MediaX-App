import 'package:equatable/equatable.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';

import '../../../../core/utils/enums.dart';

class NotificationEntity extends Equatable {
  final String id;
  final String senderId;
  final String receiverId;
  final String? postId;
  final String? commentId;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final UserData? senderUser;

  const NotificationEntity({
    required this.id,
    required this.senderId,
     this.senderUser,
    required this.receiverId,
     this.postId,
    this.commentId,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });
  NotificationEntity copyWith({
    String? id,
    String? senderId,
    UserData? senderUser,
    String? receiverId,
    String? postId,
    String? commentId,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      postId: postId ?? this.postId,
      commentId: commentId ?? this.commentId,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      senderUser: senderUser ?? this.senderUser,
    );
  }

  @override
  List<Object?> get props => [senderUser,id,senderId,receiverId,postId,commentId,type,isRead,createdAt];
}
