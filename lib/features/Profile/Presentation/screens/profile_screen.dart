
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/core/network/controller/connection_state.dart';
import 'package:social_app/features/Authentication/Presentation/controller/authentication_bloc.dart';
import 'package:social_app/features/Authentication/Presentation/controller/authentication_event.dart';
import 'package:social_app/features/Authentication/Presentation/controller/authentication_state.dart';
import 'package:social_app/features/Authentication/Presentation/screens/sign_in_screen.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_bloc.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_events.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_states.dart';
import 'package:social_app/shared/widget/base_screen.dart';

import '../../../../core/network/check_network.dart';
import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../../../Post/presentation/components/post_component.dart';
import '../components/friends_user_component.dart';
import 'edit_profile_screen.dart';



class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});
  late  UserData user;
  late  Box box;
  @override
  Widget build(BuildContext context) {
    final postBloc=BlocProvider.of<PostBloc>(context);
    final profileBloc=BlocProvider.of<ProfileBloc>(context);
    final authBloc=BlocProvider.of<AuthenticationBloc>(context);
    return   BlocBuilder<ConnectionBlocs,ConnectionStates>(
      builder:  (context, state) => LayoutBuilder(
        builder: (context, constraints) {
          final width=constraints.maxWidth;
          final height=constraints.maxHeight;
          return Scaffold(
            backgroundColor: Colors.white,
            body:!state.isConnected?  Center(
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
              onInit:() {
                final box = Hive.box<UserDataModel>('userBox');
                user = box.get('user')!;
                postBloc.add(GetPostsProfileEvent(user.userId));
                profileBloc.add(InitRealtimeEvent(profileUserId: user.userId, currentUserId: user.userId));
              } ,
              onDispose: () {

              },builder: (context) => BlocListener<AuthenticationBloc,AuthenticationState>(
                listenWhen: (previous, current) => previous.logoutStates!=current.logoutStates,
                listener: (BuildContext context, AuthenticationState state) {
                  if (state.logoutStates == LogoutStates.loaded) {
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) =>  SignInScreen()),
                            (Route)=>false
                    );
                  }
                },child: BlocBuilder<ProfileBloc,ProfileState>(
                    buildWhen: (previous, current) =>
                    previous.inComingFollowRequests!=current.inComingFollowRequests||
                        previous.outComingFollowRequests!=current.outComingFollowRequests||
                        previous.friendShips!=current.friendShips||
                        previous.myFriendShips!=current.myFriendShips||
                        previous.followActionType!=current.followActionType||previous.selectedTab!=current.selectedTab,
                    builder: (context, state) {
                      final myFriends=state.myFriendShips;
                      final selectedTab=state.selectedTab;
                      return  SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: BlocBuilder<PostBloc,PostState>(
                            buildWhen:(previous, current) => previous.postsProfile!=current.postsProfile ,
                            builder: (context, state) {
                              return  Column(
                                children: [
                                  SizedBox(
                                    height:height*0.35 ,
                                    child: Stack(
                                      alignment: AlignmentDirectional.bottomCenter,
                                      children: [
                                        Align(
                                          alignment: AlignmentDirectional.topCenter,
                                          child: Container(
                                            width: double.infinity,
                                            height: height*0.25,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.only(
                                                topLeft:Radius.circular(width*0.05) ,
                                                topRight: Radius.circular(width*0.05),
                                              ),
                                              image: DecorationImage(
                                                  image:  NetworkImage(
                                                    user.cover,
                                                  ),
                                                  fit: BoxFit.cover
                                              ),
                                            ),),
                                        ),
                                        CircleAvatar(
                                          backgroundColor: Theme.of(context).primaryColor,
                                          radius: width*0.2,
                                          child: CircleAvatar(
                                            backgroundImage: NetworkImage(
                                                user.profile),
                                            radius: width*0.19,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding:  EdgeInsets.only(top: height*0.01,bottom: height*0.01),
                                    child: Text(
                                      user.name,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: width*0.047,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    user.bio,
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontWeight: FontWeight.bold,
                                      fontSize: width*0.033,
                                    ),
                                  ),
                                  Padding(
                                    padding:  EdgeInsets.symmetric(vertical:  height*0.04),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: InkWell(
                                            onTap: (){
                                              BlocProvider.of<ProfileBloc>(context).add(ChangeSelectedTabsEvent(ShowPostsFriendUserTabs.posts));

                                            },
                                            child: Column(
                                              children: [
                                                Text(
                                                  '${state.postsProfile.length}',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: width*0.035,
                                                  ),
                                                ),
                                                Text(
                                                  'Posts',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: width*0.035,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(height:height*0.045 ,width: width*0.005,child: Container(color: Colors.grey,),),
                                        Expanded(
                                          child: InkWell(
                                            onTap: (){
                                              BlocProvider.of<ProfileBloc>(context).add(ChangeSelectedTabsEvent(ShowPostsFriendUserTabs.friends));

                                            },
                                            child: Column(
                                              children: [
                                                Text(
                                                  '${myFriends.length}',
                                                  style:TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: width*0.035,
                                                  ),
                                                ),
                                                Text(
                                                  'Friends',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: width*0.035,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          style:ButtonStyle(
                                            side: WidgetStateBorderSide.resolveWith((states)=>BorderSide(color: Colors.transparent,width: width*0.004)),
                                            backgroundColor: WidgetStateColor.resolveWith((states) => Theme.of(context).primaryColor) ,
                                          ),
                                          onPressed: (){
                                            authBloc.add(LogOutEvent());
                                          },
                                          child: Text('Log out',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,
                                            fontSize: width*0.037,),),
                                        ),
                                      ),
                                      Padding(
                                        padding:  EdgeInsets.only(left: width*0.05),
                                        child: OutlinedButton(
                                          style:ButtonStyle(
                                            side: WidgetStateBorderSide.resolveWith((states)=>BorderSide(color: Colors.teal,width: width*0.004)),
                                            backgroundColor: WidgetStateColor.resolveWith((states) => Colors.grey.shade200) ,
                                          ),
                                          onPressed: (){
                                            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context)=> EditProfileScreen()), (route) => true);

                                          },
                                          child:Icon(IconBroken.edit_Square,
                                              color: Colors.teal,
                                              size: width*0.056),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding:
                                    EdgeInsets.symmetric(vertical: height * 0.01),
                                    child:selectedTab==ShowPostsFriendUserTabs.posts?
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemBuilder: (context, index) => PostComponent(user: user,
                                        width: width*0.95,
                                        height: height*0.95,
                                        context: context,
                                        post: state.postsProfile[index],
                                      ),
                                      separatorBuilder: (context, index) =>
                                          SizedBox(height: height * 0.03),
                                      itemCount: state.postsProfile.length,
                                    ):
                                    Padding(
                                      padding:  EdgeInsets.symmetric(vertical: height*0.01),                                child: ListView.separated(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemBuilder: (context, index) {
                                        final friendShip = myFriends[index];
                                        final friendUserData = friendShip.user1?.userId == user.userId
                                            ? friendShip.user2
                                            : friendShip.user1;

                                        return FriendUserComponent(
                                          currentUser: user,
                                          friendUser: friendUserData!,
                                        );
                                      },
                                      separatorBuilder: (context, index) =>
                                          SizedBox(height: height * 0.01),
                                      itemCount: myFriends.length,
                                    ),
                                    ),
                                  ),

                                ],
                              );
                            },
                          ),
                        ),
                      );
                    }
                ),
              ),
            ),
          );
        },
      ),
    );
  }

}
