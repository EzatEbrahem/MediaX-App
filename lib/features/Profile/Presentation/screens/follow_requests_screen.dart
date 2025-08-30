import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/core/network/controller/connection_state.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Profile/Presentation/components/follow_request_component.dart';
import 'package:social_app/features/Profile/Presentation/components/follow_request_skeleton.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_bloc.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_states.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/shared/widget/icon_broken.dart';
import 'package:social_app/shared/widget/show_app_dialog_widget.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';

import '../../../../core/network/check_network.dart';
import '../../../Authentication/Data/models/user_model.dart';

class FollowRequestsScreen extends StatelessWidget {
   const FollowRequestsScreen({super.key, });

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<UserDataModel>('userBox');
    final UserData currentUser = box.get('user')!;
    final connectionBloc=BlocProvider.of<ConnectionBlocs>(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width=constraints.maxWidth;
        final height=constraints.maxHeight;
        return BlocBuilder<ConnectionBlocs,ConnectionStates>(
          builder: (context, state) => Scaffold(
            backgroundColor: Theme.of(context).primaryColor,
            appBar: AppBar(
              leading:IconButton(onPressed: (){
                Navigator.pop(context);}, icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.07,))
              ,
              title:  Text('Follow Requests',
              style: TextStyle(fontSize: width*0.048,fontWeight: FontWeight.bold,
                  color: Colors.white),),backgroundColor: Theme.of(context).primaryColor,centerTitle: true,),
            body:!connectionBloc.state.isConnected?  Container(
              width:double.infinity ,
              height: double.infinity ,
              padding:  EdgeInsets.symmetric(vertical:height*0.01,horizontal:width*0.01 ),
              decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
              child: Center(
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
                      ),
            ):
            BlocListener<ProfileBloc, ProfileState>(
              listenWhen:(previous, current) => previous.followActionState!=current.followActionState||previous.followActionType!=current.followActionType ,
              listener:(context, state) {
                if (state.followActionState == FollowActionState.success) {

                switch (state.followActionType) {
                  case FollowActionType.sendRequest:
                    showAppToast('Follow request sent', context);
                    break;
                  case FollowActionType.cancelRequest:
                    showAppToast('Follow request cancelled', context);
                    break;
                  case FollowActionType.acceptRequest:
                    showAppToast('Follow request accepted', context);
                    break;
                  case FollowActionType.rejectRequest:
                    showAppToast('Follow request rejected', context);
                    break;
                  case FollowActionType.unfriend:
                    showAppToast('Unfriended successfully', context);
                    break;
                  case null:
                   break;
                  case FollowActionType.initial:
                    break;
                }
              }
                if (state.followActionState == FollowActionState.error) {
                  showAppDialog(context: context, message: state.followError);
              }
              } ,
              child: BlocBuilder<ProfileBloc, ProfileState>(
                buildWhen: (previous, current) => previous.inComingFollowRequests!=current.inComingFollowRequests||previous.followActionState!=current.followActionState,
                builder: (context, state) {
                  final request = state.inComingFollowRequests;
                  return Padding(
                    padding:  EdgeInsets.only(top: width*0.035),
                    child: Container(
                      width:double.infinity ,
                      height: double.infinity ,
                      padding:  EdgeInsets.symmetric(vertical:height*0.01,horizontal:width*0.01 ),
                      decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
                      child:Builder(builder: (context){
                        if (state.followActionState == FollowActionState.loading) {
                          return ListView.builder(
                            itemCount: 10,
                            itemBuilder: (context, index) => FollowRequestSkeleton(width: width),
                          );
                        }
                        else if(state.inComingFollowRequests.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: height * 0.1),
                              child: SizedBox(
                                width: width,
                                height: height * 0.5,
                                child: Image.asset(
                                  "assets/no_follow_request.jpg",
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        }else{
                          return ListView.builder(
                            itemCount: state.inComingFollowRequests.length,
                            itemBuilder: (context, index) {
                              final sender = request[index].senderUser;
                              return FollowRequestComponent(
                                width: width,
                                currentUser: currentUser,
                                sender: sender,
                                request: request[index],
                              );
                            },
                          );
                        }
                      }),

                    ),
                  );

                },
              ),
            ),
          ),
        );
      },
    );
  }
}
