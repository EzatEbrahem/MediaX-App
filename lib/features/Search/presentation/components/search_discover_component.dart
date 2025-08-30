
import 'package:flutter/material.dart';
import 'package:social_app/features/Search/domain/entities/post_search_entities.dart';
import 'package:social_app/features/Search/presentation/components/post_search_component.dart';

Widget buildPostsList(BuildContext context, List<PostSearchEntities> postsToShow, double width,double height,user) {
  return  ListView.builder(
    itemCount: postsToShow.length,
    itemBuilder: (context, index) {
      final post = postsToShow[index];
      return PostSearchComponent(post: post, width: width, height: height, context: context, user: user,);
    },
  );
}
