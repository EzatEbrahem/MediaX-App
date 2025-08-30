import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/utils/enums.dart';
import '../../Domain/entities/notification_entity.dart';

class NotificationComponent extends StatelessWidget {
  final NotificationEntity notification;
  final VoidCallback onTap;

  const NotificationComponent({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width=constraints.maxWidth;
        return  Container(
          padding: EdgeInsets.symmetric(horizontal: width*0.02,vertical: width*0.01),
          margin:  EdgeInsets.symmetric(horizontal: width*0.02,vertical: width*0.01),
          decoration: BoxDecoration(color: notification.isRead?Colors.grey[200]:Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(width*0.05)),
          child: ListTile(
            onTap: onTap,
            leading: CircleAvatar(
              backgroundColor: Colors.white,
              radius: width*0.07,
              backgroundImage: NetworkImage(notification.senderUser!.profile),
            ),
            title: Text(
                style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,fontSize: width*0.039),
                 '${notification.senderUser!.name} ${_getNotificationText(notification.type)}',
                  ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: width*0.01),
              child: Text(
                timeago.format(
                  notification.createdAt,
                  locale: 'en_custom',
                  allowFromNow: true,
                ),
                style: TextStyle(color:!notification.isRead? Colors.grey[800]:Colors.grey[600],fontSize: width*0.03),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getNotificationText(NotificationType type) {
    switch (type) {
      case NotificationType.likePost:
        return 'liked your post';
      case NotificationType.likeComment:
        return 'liked your comment';
      case NotificationType.commentPost:
        return 'commented on your post';
      case NotificationType.mention:
        return 'mentioned you in comment';
      case NotificationType.followRequest:
        return 'Sent you follow request';
      case NotificationType.followAccepted:
        return 'Started following you';
      }
  }

}
