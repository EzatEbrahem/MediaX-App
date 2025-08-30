import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Home/presentation/screens/home.dart';
import 'package:social_app/features/Profile/Presentation/screens/users_profile_screen.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';

import '../controller/search_bloc.dart';
import '../controller/search_events.dart';
import '../controller/search_states.dart';

Widget buildAccountsList({required BuildContext context, required UserData user, required
List<AccountsEntities> usersToShow, required double width,required bool isRecent,
  required SearchBloc searchBloc,required  TextEditingController searchCtl, required SearchState state}) {
  return ListView.builder(
    itemCount:  usersToShow.length,
    itemBuilder: (context, index) {
      final userSearch = usersToShow[index];
      return ListTile(
        onTap: (){
          if(userSearch.userId==user.userId){
            Navigator.push(context, MaterialPageRoute(builder: (builder)=>HomeScreen(index: 3)), );

          }else{
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>UsersProfileScreen(currentUser: user, friendUser:UserData(userId: userSearch.userId, name: userSearch.name, email: userSearch.email, password: userSearch.password, phone: userSearch.phone, profile: userSearch.profile, cover: userSearch.cover, bio: userSearch.bio))), (Rote)=>true);

          }
          searchBloc.add(AddToRecentSearchEvent(userSearch));
          searchCtl.clear();
          FocusScope.of(context).unfocus();
          searchBloc.add(ClearSearchEvent());

        },
        leading: ClipRRect(
            borderRadius: BorderRadius.circular(width * 0.09),
            child: CachedNetworkImage(imageUrl: userSearch.profile , width: width * 0.13,)),
        title: Text(userSearch.name, style: TextStyle(fontWeight: FontWeight.bold,fontSize: width*0.042,color: Colors.black)),
        subtitle: Text(userSearch.bio,style: TextStyle(fontSize: width*0.033,color: Colors.grey,fontWeight: FontWeight.bold),),
        trailing:isRecent?
        IconButton(onPressed:(){
          searchBloc.add(RemoveFromRecentSearchEvent(userSearch));
        } ,icon:Icon(Icons.close,size: width*0.062,color: Colors.black,)):null,
      );
    },
  );
}
