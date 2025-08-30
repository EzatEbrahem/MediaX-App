import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/shared/widget/icon_broken.dart';

import '../controller/notification_bloc.dart';
import '../controller/notification_state.dart';

class NotificationIcon extends StatelessWidget {
  const NotificationIcon({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      buildWhen: (previous, current) => previous.unreadCount!=current.unreadCount,
      builder: (context, state) {
        final unreadCount = state.unreadCount;
        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            if(unreadCount==0)...[
              Icon(IconBroken.Notification,color: Colors.black,),
            ]else...[
              Badge(
                backgroundColor: Colors.teal,
                label: Text(unreadCount > 9 ? '9+' : unreadCount.toString(),),
                child: Icon(IconBroken.Notification,color: Colors.black,),
              ),

            ]

          ],
        );
      },
    );
  }
}
