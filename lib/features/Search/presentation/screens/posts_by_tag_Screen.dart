import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/features/Post/presentation/screens/view_posts_by_tag_screen.dart';
import 'package:social_app/shared/widget/base_screen.dart';

import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../components/post_search_component.dart';
import '../controller/search_bloc.dart';
import '../controller/search_events.dart';
import '../controller/search_states.dart';

class PostsByTagScreen extends StatelessWidget {
  final String tagId;

  const PostsByTagScreen({super.key, required this.tagId});

  @override
  Widget build(BuildContext context) {
    final searchBloc = BlocProvider.of<SearchBloc>(context);
    final box = Hive.box<UserDataModel>('userBox');
     UserData user = box.get('user')!;
    return BaseScreen(onInit:() => searchBloc..add(GetPostsByTagIdEvent(tagId)),
      onDispose: () => searchBloc..add(ClearSearchEvent()),
      builder: (context) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width=constraints.maxWidth;
            final height=constraints.maxHeight;
            return  Scaffold(backgroundColor: Theme.of(context).primaryColor,
              appBar: AppBar(leading:IconButton(onPressed: (){
                Navigator.pop(context);}, icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.07,)),
                title: Text("Posts",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: width*0.05),),backgroundColor: Theme.of(context).primaryColor,centerTitle: true,foregroundColor: Colors.white,),
              body: BlocListener<PostBloc, PostState>(
                listenWhen:(previous, current) => previous.viewPostStates!=current.viewPostStates,
                listener: (context, state) {
                  if(state.viewPostStates==ViewPostStates.viewed){
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ViewPostsByTagScreen( ),
                      ),
                    );
                  }
                },
                child: Padding(
                  padding:  EdgeInsets.only(top: width*0.035),
                  child: Container(
                    width:double.infinity ,
                    height: double.infinity ,
                    padding:  EdgeInsets.symmetric(vertical:height*0.01,horizontal:width*0.01 ),
                    decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
                    child: BlocBuilder<SearchBloc, SearchState>(
                      builder: (context, state) {
                        if (state.searchStates == SearchStates.loading) {
                          return Center(child: CircularProgressIndicator());
                        } else if (state.searchStates == SearchStates.error) {
                          return Center(child: Text(state.searchErrorMessage));
                        }else if(state.posts.isEmpty) {
                          return Center(child: Text('No posts',style: TextStyle(color: Colors.black),));
                        } else {
                          return Padding(
                            padding:  EdgeInsets.symmetric(horizontal:  width*0.01),
                            child: ListView.builder(
                              itemCount: state.posts.length,
                              itemBuilder: (_, i) {
                                final post = state.posts[i];
                                return PostSearchComponent(post: post, width: width, height: height*0.86, context: context, user: user,);
                              },
                            ),
                          );
                        }
                      },
                    ),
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
