import 'package:flutter/material.dart';

import '../../../../shared/widget/icon_broken.dart';

class TermsPrivacyScreen extends StatelessWidget {
  final String content;
  final String title;
  const TermsPrivacyScreen({super.key, required this.content,required this.title});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width=constraints.maxWidth;
        final height=constraints.maxHeight;
        return Scaffold(
          backgroundColor: Theme.of(context).primaryColor,
          appBar: AppBar( leading:IconButton(onPressed: (){
            Navigator.pop(context);}, icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.07,)),
            title: Text(title,style: TextStyle(fontSize: width*0.048,fontWeight: FontWeight.bold,color: Colors.white),),backgroundColor: Theme.of(context).primaryColor,centerTitle: true,

          ),
          body: Padding(
            padding: EdgeInsets.only(top: width*0.035),
            child: Container(
              width:double.infinity ,
              height: double.infinity ,
              padding:  EdgeInsets.symmetric(vertical:height*0.01,horizontal:width*0.01 ),
              decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
              child: SingleChildScrollView(
                padding:  EdgeInsets.symmetric(vertical: height*0.025,horizontal: width*0.05),
                child: Text(
                  content,
                  style: TextStyle(fontSize: width*0.037, height: 1.5,fontWeight: FontWeight.bold,color: Colors.black),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}