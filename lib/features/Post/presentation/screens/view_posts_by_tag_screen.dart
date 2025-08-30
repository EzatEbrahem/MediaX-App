import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Search/domain/entities/post_search_entities.dart';
import 'package:social_app/features/Search/presentation/components/post_search_component.dart';
import 'package:social_app/shared/widget/base_screen.dart';

import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';

import '../controller/post_states.dart';


class ViewPostsByTagScreen extends StatelessWidget {

   const ViewPostsByTagScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<UserDataModel>('userBox');
     UserData user = box.get('user')!;
     final postBloc=BlocProvider.of<PostBloc>(context);
    return BaseScreen(onInit:() {
      postBloc.add(ClearViewPostsTagEvent());
    },
      onDispose: () {},
      builder: (context) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width=constraints.maxWidth;
            final height=constraints.maxHeight;
            return  Scaffold(backgroundColor: Theme.of(context).primaryColor,
              appBar: AppBar(leading:IconButton(onPressed: (){
                Navigator.pop(context);}, icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.07,))
                ,title:  Text("Posts",style: TextStyle(fontSize: width*0.048,fontWeight: FontWeight.bold,color: Colors.white),),backgroundColor: Theme.of(context).primaryColor,centerTitle: true,),
              body: Padding(
                padding:  EdgeInsets.only(top: width*0.035),
                child: Container(
                  width:double.infinity ,
                  height: double.infinity ,
                  padding:  EdgeInsets.symmetric(vertical:height*0.01,horizontal:width*0.01 ),
                  decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
                  child: BlocBuilder<PostBloc, PostState>(
                    builder: (context, state) {
                      if (state.postStates == PostStates.loading) {
                        return Center(child: CircularProgressIndicator());
                      } else if (state.postStates == PostStates.error) {
                        return Center(child: Text(state.postErrorMessage));
                      }else if(state.postsByTag.isEmpty) {
                        return Center(child: Text('No posts',style: TextStyle(color: Colors.black),));
                      } else {
                        return Padding(
                          padding:  EdgeInsets.symmetric(horizontal:  width*0.01,vertical: height*0.0),
                          child: ListView.builder(
                            itemCount: state.postsByTag.length,
                            itemBuilder: (_, i) {
                              final post = state.postsByTag[i];
                              return PostSearchComponent(post:PostSearchEntities(id: post.id, userId: post.userId, createdAt: post.createdAt,user: post.user, content: post.content,imageUrl: post.imageUrl), width: width, height: height*0.86, context: context, user: user,);
                            },
                          ),
                        );
                      }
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
