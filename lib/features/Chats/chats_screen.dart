import 'package:flutter/material.dart';

class ChatsScreen extends StatelessWidget {
   const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return   LayoutBuilder(
      builder: (context, constraints) {
        final width=constraints.maxWidth;
        final height=constraints.maxHeight;
        return  Scaffold(
          backgroundColor: Colors.white,
          body: Center(child: Image.asset('assets/coming_soon.jpg',width:width*0.85,height: height*0.75,)),
        );
      },
    );
  }

}
