import 'package:flutter/material.dart';
import 'package:social_app/core/utils/enums.dart';

class NotificationTopToast extends StatelessWidget {
  final String senderName;
  final String senderImage;
  final NotificationType type;

  const NotificationTopToast({
    super.key,
    required this.senderName,
    required this.senderImage,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    String text;
    switch (type) {
      case NotificationType.likePost:
        text = 'Liked your post 🤍';
        break;
      case  NotificationType.commentPost:
        text = 'Commented on your post 💬';
        break;
      case  NotificationType.mention:
        text = 'Mentioned you in comment 🔔';
        break;
      case NotificationType.likeComment:
        text = 'Liked your comment 🤍';
        break;
      case NotificationType.followRequest:
        text = 'Sent you follow request';
        break;
      case NotificationType.followAccepted:
        text = 'Started following you';
        break;

    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width=constraints.maxWidth;
        return Container(
          padding:  EdgeInsets.all(width*0.03),
          decoration: BoxDecoration(
            color:Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(width*0.09),
          ),
          child: Row(
            children: [
              Padding(
                padding:  EdgeInsets.only(right: width*0.04),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: NetworkImage(senderImage),
                  radius: width*0.07,
                ),
              ),
              Expanded(
                child: Text(
                '$senderName $text',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: width * 0.037,
                      decoration: TextDecoration.none,
                    ),
                  maxLines: 2,
                ),
              ),

            ],
          ),
        );
      },
    );
  }
}
