import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:social_app/shared/widget/icon_broken.dart';
import 'package:social_app/features/Chats/chats_screen.dart';
import 'package:social_app/features/Post/presentation/screens/feeds_screen.dart';
import 'package:social_app/features/Search/presentation/screens/search_screen.dart';

import '../../../Profile/Presentation/screens/profile_screen.dart';

class HomeStates extends Equatable{
final int currentIndex;
final List<GButton> listOfNavigationButton;
final List<Widget> listOfHomeDescriptions;

const HomeStates({
   this.currentIndex=0,
   this.listOfNavigationButton=const[
     GButton(
       icon:IconBroken.home,
       text: 'Home',
     ),
     GButton(
       icon: IconBroken.chat,
       text: 'Chats',
     ),
     GButton(
       icon: IconBroken.search_,
       text: 'Search',
     ),
     GButton(
       icon: IconBroken.user1,
       text: 'Profile',
     ),
   ],
 required this.listOfHomeDescriptions,

});
HomeStates copyWith({
  int? currentIndex,
  List<GButton>? listOfNavigationButton,
  List<Widget>? listOfHomeDescriptions,
}){
  return HomeStates(
    currentIndex:currentIndex??this.currentIndex ,
    listOfNavigationButton: listOfNavigationButton??this.listOfNavigationButton,
    listOfHomeDescriptions:listOfHomeDescriptions??[FeedsScreen(),ChatsScreen(),SearchScreen(),ProfileScreen()] ,
  );
}

  @override
  List<Object?> get props =>
      [
        currentIndex,
        listOfNavigationButton,
        listOfHomeDescriptions
      ];

}