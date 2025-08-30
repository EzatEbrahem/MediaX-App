import '../../../../core/utils/enums.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../Domain/entities/notification_entity.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.senderId,
    required super.receiverId,
    super.postId,
    super.commentId,
    required super.type,
    required super.isRead,
    required super.createdAt,
     super.senderUser,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      senderId: json['sender_id'],
      senderUser:UserDataModel.fromJson(json['users']),
      receiverId: json['receiver_id'],
      postId: json['post_id'],
      commentId: json['comment_id'],
      type: NotificationType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => NotificationType.likePost,
      ),
      isRead: json['is_read'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'sender_id': senderId,
    'receiver_id': receiverId,
    'post_id': postId,
    'comment_id': commentId,
    'type': type.name,
    'is_read': isRead,
    'created_at': createdAt.toIso8601String(),
  };
  factory NotificationModel.fromEntity(NotificationEntity notification) =>
      NotificationModel(id: notification.id, senderId: notification.senderId, receiverId: notification.receiverId,
          postId: notification.postId, commentId: notification.commentId, type: notification.type, isRead: notification.isRead,
          createdAt: notification.createdAt, senderUser: notification.senderUser != null
            ? UserDataModel.fromEntity(notification.senderUser!)
            : UserDataModel.empty(), );

  NotificationEntity toEntity() => NotificationEntity(id: id, senderId: senderId, receiverId: receiverId,
      postId: postId, commentId: commentId, type: type, isRead: isRead, createdAt: createdAt, senderUser: senderUser, );

}
