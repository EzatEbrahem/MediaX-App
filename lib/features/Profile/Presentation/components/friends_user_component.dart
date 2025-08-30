import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Profile/Domain/entities/follow_request_entity.dart';
import 'package:social_app/features/Profile/Presentation/screens/profile_screen.dart';
import 'package:social_app/features/Profile/Presentation/screens/users_profile_screen.dart';
import '../../../../core/utils/enums.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../controller/profile_bloc.dart';
import '../controller/profile_events.dart';
import '../controller/profile_states.dart';

class FriendUserComponent extends StatelessWidget {
  final UserData currentUser;
  final UserData friendUser;
  const FriendUserComponent({
    super.key,
    required this.currentUser,
    required this.friendUser,
  });

  @override
  Widget build(BuildContext context) {
    final profileBloc = BlocProvider.of<ProfileBloc>(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width=constraints.maxWidth;
        return BlocBuilder<ProfileBloc, ProfileState>(
          buildWhen: (prev, curr) =>
          prev.friendShips != curr.friendShips ||prev.myFriendShips!=curr.myFriendShips||
              prev.outComingFollowRequests != curr.outComingFollowRequests ||
              prev.inComingFollowRequests != curr.inComingFollowRequests,
          builder: (context, state) {
            final isFriend = state.myFriendShips.any(
                  (f) =>
              (f.user1Id == currentUser.userId && f.user2Id == friendUser.userId) ||
                  (f.user2Id == currentUser.userId && f.user1Id == friendUser.userId),
            );
            final isRequestSent = state.outComingFollowRequests.any(
                  (req) =>
              req.senderId == currentUser.userId &&
                  req.receiverId == friendUser.userId,
            );
            FollowRequestEntity? requestSent;
            if (isRequestSent) {
              requestSent = state.outComingFollowRequests.firstWhere(
                    (req) =>
                req.senderId == currentUser.userId &&
                    req.receiverId == friendUser.userId,
              );
            }
            final isRequestReceived = state.inComingFollowRequests.any(
                  (req) =>
              req.senderId == friendUser.userId &&
                  req.receiverId == currentUser.userId,
            );
            Widget trailingWidget;
            if (currentUser.userId == friendUser.userId) {
              trailingWidget = const SizedBox.shrink();
            }else if (isFriend) {
              trailingWidget = ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[900],),
                onPressed: () {
                  profileBloc.add(UnfriendEvent(
                      currentUser.userId,
                      friendUser.userId));
                },
                child:  Text("Unfriend",style: TextStyle(fontSize: width*0.031,fontWeight: FontWeight.bold,color: Colors.white),),
              );
            } else if (isRequestSent) {
              trailingWidget = ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]),
                onPressed: () {
                  profileBloc.add(CancelFollowRequestEvent(
                      requestSent!.id));
                },
                child:  Text("Cancel Request",style: TextStyle(fontWeight: FontWeight.bold,fontSize: width*0.031,color: Colors.white),),
              );
            } else if (isRequestReceived) {
              trailingWidget = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(Theme.of(context).primaryColor),
                      shape: WidgetStateProperty.all<CircleBorder>(const CircleBorder()),
                    ),
                    icon:  Icon(Icons.check, color: Colors.white,size: width*0.06,),
                    onPressed: () {
                      profileBloc.add(
                          RespondToFollowRequestEvent(
                            state.inComingFollowRequests
                                .firstWhere((r) =>
                            r.senderId == friendUser.userId &&
                                r.receiverId == currentUser.userId)
                                .id,
                            FollowRequestType.accepted,
                            currentUser,
                          ));
                    },
                  ),
                  SizedBox(width: width*0.02,),
                  IconButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(Colors.red[900]!),
                      shape: WidgetStateProperty.all<CircleBorder>(const CircleBorder()),
                    ),
                    icon:  Icon(Icons.close, color: Colors.white,size: width*0.06,),
                    onPressed: () {
                      profileBloc.add(
                        RespondToFollowRequestEvent(
                          state.inComingFollowRequests
                              .firstWhere((r) =>
                          r.senderId == friendUser.userId &&
                              r.receiverId == currentUser.userId)
                              .id,
                          FollowRequestType.rejected,
                          currentUser,
                        ),
                      );
                    },
                  ),

                ],
              );
            } else {
              trailingWidget = ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor),
                onPressed: () {
                  profileBloc.add(SendFollowRequestEvent(
                      sender:  currentUser, receiver:  friendUser));
                },
                child:  Text("Follow",style: TextStyle(fontSize: width*0.031,fontWeight: FontWeight.bold,color: Colors.white),),
              );
            }

            return Card(
              color: Colors.grey[200],
              margin:  EdgeInsets.symmetric( horizontal: width*0.01),
              child: ListTile(
                onTap: (){
                  if (currentUser.userId == friendUser.userId){
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>ProfileScreen()), (Route)=>true);

                  }else{
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>UsersProfileScreen(currentUser: currentUser, friendUser: friendUser)), (Route)=>true);

                  }
                },
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(friendUser.profile),
                  radius: width*0.07,
                ),
                title: Text(friendUser.name,
                    style:  TextStyle(overflow: TextOverflow.ellipsis,fontWeight: FontWeight.bold,fontSize: width*0.04,color: Colors.black)),
                subtitle: Text(friendUser.bio,style: TextStyle(fontWeight: FontWeight.bold,fontSize: width*0.03,color: Colors.grey),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: trailingWidget,
              ),
            );
          },
        );
      },

    );
  }
}
