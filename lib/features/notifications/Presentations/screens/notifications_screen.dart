import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/core/network/controller/connection_state.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/notifications/Presentations/components/notification_component.dart';
import 'package:social_app/features/notifications/Presentations/components/notification_skeleton.dart';
import 'package:social_app/features/notifications/Presentations/screens/view_post_screen.dart';
import 'package:social_app/shared/widget/base_screen.dart';

import '../../../../core/network/check_network.dart';
import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../Profile/Presentation/screens/users_profile_screen.dart';
import '../controller/notification_bloc.dart';
import '../controller/notification_events.dart';
import '../controller/notification_state.dart';

class NotificationScreen extends StatelessWidget {
   const NotificationScreen({super.key,});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<UserDataModel>('userBox');
    final UserData currentUser = box.get('user')!;
    final notifyBloc=BlocProvider.of<NotificationBloc>(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width=constraints.maxWidth;
        final height=constraints.maxHeight;
        return BlocBuilder<ConnectionBlocs,ConnectionStates>(
          builder: (context, state) => Scaffold(
            backgroundColor: Theme.of(context).primaryColor,
            appBar: AppBar(
              leading:IconButton(onPressed: (){
              Navigator.pop(context);}, icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.07,))
              ,title:  Text("Notifications",style: TextStyle(fontSize: width*0.048,fontWeight: FontWeight.bold,color: Colors.white),),backgroundColor: Theme.of(context).primaryColor,centerTitle: true,),
            body: Padding(
              padding:  EdgeInsets.only(top: width*0.035),
              child: Container(
                width:double.infinity ,
                height: double.infinity ,
                padding:  EdgeInsets.symmetric(vertical:height*0.01,horizontal:width*0.01 ),
                decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
                child:!state.isConnected? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/no_connection.jpg",
                        width: double.infinity,
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final service = InternetConnectionService();
                          final isConnected = await service.checkNow();
                          if (!isConnected) {
                            showAppToast('Still no connection', context);
                          }
                        },
                        child:  Text("Retry",style: TextStyle(color:Theme.of(context).primaryColor,fontWeight: FontWeight.bold),),
                      ),
                    ],
                  ),
                ):BaseScreen(
                  onInit: () {
                    notifyBloc.add(StartNotifications(currentUser.userId)) ;
                  },
                  onDispose: () {

                  },
                  builder: (context) =>  BlocBuilder<NotificationBloc, NotificationState>(
                    buildWhen: (previous, current) => previous.unreadCount!=current.unreadCount||previous.notificationStatus!=current.notificationStatus,
                    builder: (context, state) {
                      if (state.notificationStatus == NotificationStatus.loading) {
                        return ListView.builder(
                          itemCount: 10,
                          itemBuilder: (context, index) {
                            return NotificationSkeleton();
                          },);
                      }
                      else if (state.notificationStatus!=NotificationStatus.loading&&state.notifications.isEmpty) {
                        return  Center(
                          child:Padding(
                          padding:  EdgeInsets.only(bottom: height*0.1),
                          child: SizedBox(
                            width:width,
                            height:height*0.5,
                            child: Image.asset(
                              "assets/no_notifications.png",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ), );
                      }
                      return ListView.builder(
                        itemCount: state.notifications.length,
                        itemBuilder: (context, index) {
                          final notification = state.notifications[index];
                          return NotificationComponent(
                            notification: notification,
                            onTap: () {
                              context.read<NotificationBloc>().add(MarkAsReadEvent(notification.id));
                              if(notification.type==NotificationType.followRequest||notification.type==NotificationType.followAccepted){
                                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>UsersProfileScreen(currentUser: currentUser, friendUser: notification.senderUser!)), (Route)=>true);
                              }else{
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ViewPostScreen( postId: notification.postId, ),
                                  ),
                                );
                              }

                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
