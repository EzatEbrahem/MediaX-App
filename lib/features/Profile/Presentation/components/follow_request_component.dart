import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Profile/Domain/entities/follow_request_entity.dart';

import '../../../../core/utils/enums.dart';
import '../controller/profile_bloc.dart';
import '../controller/profile_events.dart';
import '../screens/users_profile_screen.dart';

class FollowRequestComponent extends StatelessWidget {
  final double width;
  final FollowRequestEntity request;
  final UserData? sender;
  final UserData currentUser;
  const FollowRequestComponent({super.key,required this.width,required this.request,required this.sender,required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: width*0.02,vertical: width*0.01),
      margin:  EdgeInsets.symmetric(horizontal: width*0.02,vertical: width*0.01),
      decoration: BoxDecoration(color: Colors.grey[200],
          borderRadius: BorderRadius.circular(width*0.05)),
      child: GestureDetector(
        onTap: (){
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>UsersProfileScreen(currentUser: currentUser, friendUser: sender!)), (Route)=>true);
        },
        child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.white,
              radius: width*0.075,
              backgroundImage: NetworkImage(sender!.profile),
            ),
            title: Text(
              style: TextStyle(overflow: TextOverflow.ellipsis,color: Colors.black,fontWeight: FontWeight.bold,fontSize: width*0.039),
              sender!.name,
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: width*0.01),
              child: Text(
                sender!.bio,
                style: TextStyle(overflow: TextOverflow.ellipsis,color: Colors.grey,fontSize: width*0.03),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all<Color>(Theme.of(context).primaryColor),
                    shape: WidgetStateProperty.all<CircleBorder>(const CircleBorder()),
                  ),
                  icon:  Icon(Icons.check, color: Colors.white,size: width*0.06,),
                  onPressed: () {
                    context.read<ProfileBloc>().add(
                      RespondToFollowRequestEvent(
                        request.id,
                        FollowRequestType.accepted,
                        currentUser,
                      ),
                    );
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
                    context.read<ProfileBloc>().add(
                      RespondToFollowRequestEvent(
                        request.id,
                        FollowRequestType.rejected,
                        currentUser,
                      ),
                    );
                  },
                ),
              ],
            )

        ),
      ),
    );
  }
}
