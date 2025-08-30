import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';

import '../../../../shared/widget/base_screen.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../Post/presentation/components/post_component.dart';
import '../../../Post/presentation/controller/post_bloc.dart';
import '../../../Post/presentation/controller/post_states.dart';

class ViewPostScreen extends StatelessWidget {
  final postId;
   ViewPostScreen({super.key, required this.postId});
late UserData user;
  @override
  Widget build(BuildContext context) {
    final box = Hive.box<UserDataModel>('userBox');
    UserData user = box.get('user')!;
    return BaseScreen(onInit:() {},
      onDispose: () {},
      builder: (context) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width=constraints.maxWidth;
            final height=constraints.maxHeight;
            return  Scaffold(backgroundColor: Theme.of(context).primaryColor,
              appBar: AppBar(leading:IconButton(onPressed: (){
                Navigator.pop(context);}, icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.07,))
                ,title: Text("Post",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: width*0.05),),backgroundColor: Theme.of(context).primaryColor,centerTitle: true,foregroundColor: Colors.white,),
              body: Padding(
                padding:  EdgeInsets.only(top: width*0.035),
                child: Container(
                  width:double.infinity ,
                  height: double.infinity ,
                  decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
                  child: BlocBuilder<PostBloc, PostState>(
                    builder: (context, state) {
                        return Padding(
                          padding:  EdgeInsets.symmetric(vertical: height*0.02,horizontal: width*0.01),
                          child: ListView.builder(
                            itemCount: 1,
                            itemBuilder: (_, i) {
                              for(final p in state.posts){
                                if(p.id==postId){
                                  return PostComponent(post:p, width: width*0.98, height: height*0.86, context: context, user: user,);
                                }
                              }
                              return null;
                            },
                          ),
                        );
                    },
                  ),
                ),
              ),
            );
          },

        );
      },
    );
  }
}
