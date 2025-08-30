import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:social_app/shared/widget/icon_broken.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';

import '../../../Home/presentation/screens/home.dart';
import '../../../Profile/Presentation/screens/users_profile_screen.dart';

class ShowCommentLikeUserComponent extends StatelessWidget {
  final List<UserData> users;
  final UserData currentUser;
  const ShowCommentLikeUserComponent({super.key, required this.users,required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final width =constraints.maxWidth;
          final height =constraints.maxHeight;
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize:0.90,
            minChildSize: 0.5,
            maxChildSize: 0.90,
            builder: (_, controller) {
              final bottomInset = MediaQuery.of(context).viewInsets.bottom;
              return AnimatedPadding(
                duration: Duration(milliseconds: 300),
                padding: EdgeInsets.only(bottom: bottomInset),
                child: Padding(
                  padding:  EdgeInsets.symmetric(vertical: height*0.03,),
                  child:Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        height: height*0.0045,
                        width: width*0.15,
                        margin: EdgeInsets.only(bottom: height*0.016),
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(width*0.08),
                        ),
                      ),
                      Padding(
                        padding:  EdgeInsets.only(top: height*0.01,bottom: height*0.01),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                          Icon(IconBroken.heart,color: Colors.red,size: width*0.055,),
                          Padding(
                            padding:  EdgeInsets.only(left: width*0.015),
                            child: Text('${users.length}'),
                          ),
                        ],),
                      ),
                      Container(
                        height: height*0.001,
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: height*0.016),
                        decoration: BoxDecoration(
                          color: Colors.grey,

                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.only(top: height*0.01),
                          itemBuilder: (_, index) {
                            return GestureDetector(
                              onTap: () {
                                if(users[index].userId!=currentUser.userId){
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => UsersProfileScreen( currentUser:currentUser , friendUser: users[index],)));
                              }else{
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => HomeScreen(index: 3)));
                                }
                              },
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: width * 0.07,
                                  backgroundImage: CachedNetworkImageProvider(users[index].profile),
                                ),
                                title: Text(
                                  users[index].name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: width * 0.04,
                                  ),
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (_, __) =>  Padding(
                            padding:  EdgeInsets.symmetric(horizontal: width*0.045),
                            child: Divider(height: height*0.035,color: Colors.grey,),
                          ),
                          itemCount: users.length,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
    );
  }
}
