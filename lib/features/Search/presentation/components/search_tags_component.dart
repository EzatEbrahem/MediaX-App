import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';

import '../controller/search_bloc.dart';
import '../controller/search_events.dart';
import '../controller/search_states.dart';
import '../screens/posts_by_tag_Screen.dart';

Widget buildTagsList(BuildContext context, List<TagSearchEntities> tagsList, double width,isRecent,
    SearchBloc searchBloc, TextEditingController searchCtl, SearchState state) {
  return ListView.builder(
    itemCount:  tagsList.length,
    itemBuilder: (context, index) {
      final tag = tagsList[index];
      return ListTile(
        onTap: (){
          if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
            showAppToast('Still connection lost', context);
            return;
          }
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => PostsByTagScreen(tagId: tag.id),
          ));
          searchBloc.add(AddToRecentTagsSearchEvent(tag));
          searchCtl.clear();
          FocusScope.of(context).unfocus();
          searchBloc.add(ClearSearchEvent());

        },
        leading: ClipRRect(
            borderRadius: BorderRadius.circular(width * 0.09),
            child: Text('#',style: TextStyle(color: Theme.of(context).primaryColor,fontSize: width*0.065,fontWeight: FontWeight.bold),)),
        title: Text(tag.name, style: TextStyle(fontWeight: FontWeight.bold,fontSize: width*0.042,color: Colors.black)),
        subtitle: Text('${tag.postsId.length} Posts',style: TextStyle(fontSize: width*0.033,color: Colors.grey,fontWeight: FontWeight.bold),),
        trailing:isRecent?
        IconButton(onPressed:(){
          searchBloc.add(RemoveFromRecentTagsSearchEvent(tag));
        } ,icon:Icon(Icons.close,size: width*0.062,color: Colors.black,)):null,
      );
    },
  );
}
