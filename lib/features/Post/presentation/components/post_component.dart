import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Home/presentation/screens/home.dart';
import 'package:social_app/features/Post/presentation/components/comment_component.dart';
import 'package:social_app/features/Post/presentation/components/content_post_component.dart';
import 'package:social_app/features/Post/presentation/components/show_post_like_user_component.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/features/Post/presentation/screens/edite_post_screen.dart';
import 'package:social_app/features/Profile/Presentation/screens/users_profile_screen.dart';
import 'package:social_app/shared/widget/base_screen.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../domain/entities/post.dart';
import '../controller/post_events.dart';

class PostComponent extends StatelessWidget {
  final double width;
  final double height;
  final BuildContext context;
  final Post post;
  final UserData user;
  final int? likesCount;
  final int? commentsCount;

  const PostComponent({
    super.key,
    required this.width,
    required this.height,
    required this.context,
    required this.post,
    required this.user,
     this.likesCount,
     this.commentsCount,
  });
  @override
  Widget build(BuildContext context){
    final postBloc = BlocProvider.of<PostBloc>(context);
    return BaseScreen(
      onInit: () {
        postBloc.add(StartLikeRealtimeEvent(post.id, user));
        postBloc.add(GetCommentsFromPostEvent(post.id));
      },
      onDispose: () =>
          postBloc.add(StopListeningToLikesEvent(post.id)),
      builder: (BuildContext context) {
        return BlocListener<PostBloc,PostState>(
          listenWhen:(previous, current) => previous.postStates!=current.postStates ,
          listener: (context, state) {

          },
          child: BlocBuilder<PostBloc,PostState>(
              buildWhen: (previous, current) =>
              previous.postTimes[post.id]!=current.postTimes[post.id]||
                  previous.isLiked[post.id] != current.isLiked[post.id] ||
                  previous.userLikes[post.id]?.length!= current.userLikes[post.id]?.length
                  ||previous.comments[post.id]!=current.comments[post.id],
              builder: (context, state)
              {
              final isLiked = state.isLiked[post.id]??false;
              final likesCounts = state.userLikes[post.id]?.length ?? likesCount ?? 0;
              final commentsCounts =
                  state.comments[post.id]?.length ?? commentsCount ?? 0;
              return Card(
                color: Colors.white,
                elevation: 6,
                shadowColor: Colors.black,
                clipBehavior: Clip.antiAliasWithSaveLayer,
                child: Padding(
                  padding: EdgeInsets.all(width * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: (){
                              if(post.user?.userId!=user.userId){
                              Navigator.push(context, MaterialPageRoute(builder: (_) => UsersProfileScreen(currentUser: user,friendUser:post.user!,)));
                              }else{
                              Navigator.push(context, MaterialPageRoute(builder: (_) => HomeScreen(index: 3)));
                              }
                              },
                            child: Padding(
                              padding: EdgeInsets.only(right: width * 0.035),
                              child: ClipOval(
                                child: SizedBox(
                                  width: width * 0.13,
                                  height: width * 0.13,
                                  child: CachedNetworkImage(
                                    imageUrl: post.user!.profile ,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) => Icon(Icons.person),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: (){
                                    if(post.user?.userId!=user.userId){
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => UsersProfileScreen(currentUser: user,friendUser:post.user!,)));
                                    }else{
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => HomeScreen(index: 3)));
                                    }
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.only(right: width * 0.01),
                                    child: Text(
                                      post.user?.name ?? 'Unknown User',
                                      overflow: TextOverflow.clip,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: width * 0.042,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  state.postTimes[post.id] ?? '',
                                  style: TextStyle(
                                    color: Colors.black45,
                                    fontWeight: FontWeight.bold,
                                    fontSize: width * 0.031,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if(post.userId==user.userId)...[
                          PopupMenuButton<String>(
                      color: Colors.white,
                      elevation: 10,clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Colors.black,
                      borderRadius: BorderRadius.circular(width*0.08),
                      menuPadding: EdgeInsets.zero,
                      onSelected: (value) {
                        if (value == 'delete') {
                          if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                            showAppToast('Still connection lost', context);
                            return;
                          }
                            context.read<PostBloc>().add(DeletePostEvent(post.id));
                        }
                        if (value == 'edite') {
                          if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                            showAppToast('Still connection lost', context);
                            return;
                          }
                          Navigator.push(context, MaterialPageRoute(builder: (builder)=>EditePostScreen(post: post)));
                        }
                      },
                      itemBuilder: (context) => [
                         PopupMenuItem<String>(
                          value: 'delete',
                          child: Text('Delete Post',style: TextStyle(fontSize: width*0.035),),
                        ),
                        PopupMenuItem<String>(
                          value: 'edite',
                          child: Text('Edite Post',style: TextStyle(fontSize: width*0.035),),
                        ),
                      ],
                      child: IconButton(
                        icon: Icon(
                          Icons.more_horiz,
                          color: Colors.black,
                          size: width * 0.05,
                        ),
                        onPressed: null,
                      ),
                    ),
                          ],
                        ],
                      ),
                      // Separator
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        child: Container(
                          width: double.infinity,
                          height: height * 0.0015,
                          color: Colors.grey[300],
                        ),
                      ),

                      if(post.content != null && post.content!.isNotEmpty)...[
                        Padding(
                          padding: EdgeInsetsDirectional.only(bottom: height * 0.03),
                          child: ContentPostComponent(
                            content: post.content, width: width,),
                        ),
                      ],
                      // Post Image
                      if (post.imageUrl
                          .toString()
                          .isNotEmpty) ...[
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                              top: height * 0.02, bottom: height * 0.025),
                          child: CachedNetworkImage(
                            imageUrl: post.imageUrl.toString(),
                            fit: BoxFit.fill,
                            imageBuilder: (context, imageProvider) =>
                                Container(
                                  width: double.infinity,
                                  height: height * 0.65,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(width * 0.05),
                                    image: DecorationImage(
                                      image: imageProvider,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      ],

                      // Likes & Comments count
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Still connection lost', context);
                                  return;
                                }
                                if (state.userLikes[post.id]!.isNotEmpty) {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    shape:  RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.vertical(top: Radius.circular(width*0.05)),
                                    ),
                                    builder: (_) =>  ShowPostLikeUserComponent(
                                      currentUser: user,
                                      users: state.userLikes[post.id]!,),
                                  );

                                }
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    IconBroken.heart,
                                    size: width * 0.05,
                                    color: Colors.red,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(left: width * 0.015),
                                    child: Text(
                                      '$likesCounts',
                                      style: TextStyle(
                                        fontSize: width * 0.033,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Still connection lost', context);
                                  return;
                                }
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  shape:  RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.vertical(top: Radius.circular(width*0.08)),
                                  ),
                                  builder: (_) =>  CommentComponent(user: user,post: post,),
                                );
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    IconBroken.chat,
                                    size: width * 0.05,
                                    color: Theme
                                        .of(context)
                                        .primaryColor,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(left: width * 0.015),
                                    child: Text(
                                      '$commentsCounts Comment',
                                      style: TextStyle(
                                        fontSize: width * 0.033,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Separator
                      Padding(
                        padding: EdgeInsets.only(bottom: height * 0.025),
                        child: Container(
                          width: double.infinity,
                          height: height * 0.0015,
                          color: Colors.grey[300],
                        ),
                      ),

                      // Comment Field & Like Button
                      Padding(
                        padding: EdgeInsets.only(bottom: height * 0.015),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () =>Navigator.push(context, MaterialPageRoute(builder: (_) => HomeScreen(index: 3))),
                               child: Padding(
                                padding: EdgeInsets.only(right: width * 0.04),
                                child:ClipOval(
                                  child: SizedBox(
                                    width: width * 0.13,
                                    height: width * 0.13,
                                    child: CachedNetworkImage(
                                      imageUrl: user.profile ?? '',
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) => Icon(Icons.person),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                    showAppToast('Still connection lost', context);
                                    return;
                                  }
                                  context.read<PostBloc>().add(SetReplyToEvent(null));
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.white,
                                    shape:  RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.vertical(top: Radius.circular(width*0.08)),
                                    ),
                                    builder: (_) =>  CommentComponent(user: user,post: post,),
                                  );
                                },
                                child: Container(
                                  height: height * 0.06,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius:
                                    BorderRadius.circular(width * 0.08),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        top: height * 0.013,
                                        left: width * 0.04),
                                    child: Text(
                                      'Write a comment ...................',
                                      style: TextStyle(
                                        fontSize: width * 0.034,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: width * 0.04),
                              child: InkWell(
                                onTap: () {
                                  if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                    showAppToast('Still connection lost', context);
                                    return;
                                  }
                                  final bloc = context.read<PostBloc>();
                                  if (isLiked) {
                                    bloc.add(UnlikePostEvent( post: post, userId: user.userId, user: user));
                                  } else {
                                    bloc.add(LikePostEvent( post,user.userId,user));
                                  }
                                },
                                child: Row(
                                  children: [
                                    Icon(
                                      IconBroken.heart,
                                      size: width * 0.06,
                                      color: isLiked ? Colors.red : Colors.grey,
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(left: width * 0.015),
                                      child: Text(
                                        isLiked ?'Liked':'Like',
                                        style: TextStyle(
                                          fontSize: width * 0.035,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
              }
          ),
        );
      },
    );
  }


}
