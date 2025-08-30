import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Post/domain/entities/comment.dart';
import 'package:social_app/features/Post/presentation/components/show_comment_like_user_component.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/features/Profile/Presentation/screens/users_profile_screen.dart';
import 'package:social_app/features/notifications/Presentations/controller/notification_bloc.dart';
import 'package:social_app/features/notifications/Presentations/controller/notification_events.dart';
import 'package:social_app/shared/widget/base_screen.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/network/controller/connection_bloc.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../../../Home/presentation/screens/home.dart';
import '../../../notifications/Domain/entities/notification_entity.dart';

class CommentTreeWidget extends StatelessWidget {
  final Comment comment;
  final List<Comment>? allComments;
  final TextEditingController controller;
  final UserData user;
  final String postId;
  final FocusNode mainFieldFocusNode;
  bool showReplies = false;
   CommentTreeWidget({
    super.key,
    required this.comment,
    required this.allComments,
    required this.controller,
    required this.user,
    required this.postId,
    required this.mainFieldFocusNode,
  });


  @override
  Widget build(BuildContext context) {
    final postBloc = BlocProvider.of<PostBloc>(context);
    return BaseScreen(
      onInit: (){
        context.read<PostBloc>().add(SetReplyToEvent(null));
        postBloc.add(StartCommentLikeRealtimeEvent(comment.id,user));
      },
      onDispose: (){
        postBloc.add(StopListeningToCommentLikesEvent(comment.id));
      },
      builder: (context) =>  BlocBuilder<PostBloc,PostState>(
        buildWhen: (previous, current) =>previous.visibleReplies!=current.visibleReplies||previous.isLikedComment[comment.id] != current.isLikedComment[comment.id] ||
      previous.userLikesComment[comment.id]?.length!= current.userLikesComment[comment.id]?.length,
        builder: (context, state) {
          final isLikedComment = state.isLikedComment[comment.id]??false;
          final commentLikeCount = state.userLikesComment[comment.id]?.length??0;
          final isRootComment = comment.parentCommentId == null;
          final rootParentId = isRootComment ? comment.id : Comment.getRootParentId(comment,allComments);
          final replies = allComments!
              .where((c) => Comment.getRootParentId(c,allComments) == rootParentId && c.id != comment.id)
              .toList();
          return  LayoutBuilder(
            builder: (context, constraints) {
              final width=constraints.maxWidth;
              final height=constraints.maxHeight;
              return  Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: GestureDetector(
                      onTap: () {
                        if(comment.user?.userId!=user.userId){
                          Navigator.push(context, MaterialPageRoute(builder: (_) => UsersProfileScreen( currentUser:user , friendUser: comment.user!,)));
                        }else{
                          Navigator.push(context, MaterialPageRoute(builder: (_) => HomeScreen(index: 3)));
                        }
                      },
                      child: ClipOval(
                        child: SizedBox(
                          width: width * 0.13,
                          height: width * 0.13,
                          child: CachedNetworkImage(
                            imageUrl: comment.user?.profile ?? '',
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => Icon(Icons.person),
                          ),
                        ),
                      ),
                    ),
                    title: GestureDetector(
                      onTap: () {
                        if(comment.user?.userId!=user.userId){
                          Navigator.push(context, MaterialPageRoute(builder: (_) => UsersProfileScreen( currentUser:user , friendUser: comment.user!,)));
                        }else{
                          Navigator.push(context, MaterialPageRoute(builder: (_) => HomeScreen(index: 3)));
                        }
                      },child: Text(comment.user!.name,
                        style: TextStyle(
                          fontSize: width*0.046,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,),),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex:10,
                              child: Padding(
                                padding:  EdgeInsets.symmetric(vertical:width*0.013),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      if (comment.parentCommentId != null&&Comment.getParentUser(comment.parentCommentId!,allComments,comment)!=user)
                                        TextSpan(
                                          text: '@${Comment.getParentUser(comment.parentCommentId!,allComments,comment)?.name} ',
                                          style:  TextStyle(
                                            fontSize: width*0.045,
                                            color: Colors.teal,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              final parentUser = Comment.getParentUser(comment.parentCommentId!,allComments,comment);
                                              if (parentUser != null){
                                                  Navigator.push(context, MaterialPageRoute(builder: (_) => UsersProfileScreen(currentUser: user,friendUser:parentUser ,)));
                                              }
                                            },
                                        ),
                                      TextSpan(
                                        text: comment.content,
                                        style:  TextStyle(
                                          fontSize: width*0.04,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Spacer(),
                            Row(
                              children: [
                                IconButton(
                                  icon:  Icon(
                                    IconBroken.heart,
                                    size: width * 0.06,
                                    color: isLikedComment ? Colors.red : Colors.grey,
                                  ),
                                  onPressed: () {
                                    if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                      showAppToast('Still connection lost', context);
                                      return;
                                    }
                                    if (isLikedComment) {
                                      context.read<PostBloc>().add(
                                        UnlikeCommentEvent(comment.id, user.userId,user),

                                      );
                                    } else {
                                      context.read<PostBloc>().add(
                                        LikeCommentEvent(comment.id, user.userId,user),
                                      );
                                      if(comment.userId!=user.userId){
                                      context.read<NotificationBloc>().add(
                                        SendNotificationEvent(
                                          NotificationEntity(
                                          id: '',
                                          senderId: user.userId,
                                          receiverId: comment.userId,
                                          postId: postId,
                                          type:  NotificationType.likeComment,
                                          isRead: false,
                                          createdAt: DateTime.now(),
                                          commentId: comment.id,
                                        ),),
                                      );

                                      }

                                    }

                                  },
                                ),
                                GestureDetector(
                                  onTap: (){
                                    if (commentLikeCount!=0) {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        shape:  RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.vertical(top: Radius.circular(width*0.05)),
                                        ),
                                        builder: (_) =>  ShowCommentLikeUserComponent(
                                          currentUser:user,
                                          users: state.userLikesComment[comment.id]!,),
                                      );
                                    }
                                  },
                                  child: Text(
                                    '${commentLikeCount==0?'':commentLikeCount}'  ,
                                    style: TextStyle(
                                      fontSize: width * 0.035,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),

                        Row(
                          children: [
                            Padding(
                              padding:  EdgeInsets.only(right: width*0.025),
                              child: Text(
                                timeago.format(
                                  comment.createdAt,
                                  locale: 'en_custom',
                                  allowFromNow: true,
                                ),
                                style: TextStyle(
                                  fontSize:width*0.038,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,),
                              ),
                            ),
                            Padding(
                              padding:  EdgeInsets.only(right: width*0.025),
                              child: GestureDetector(
                                onTap: () {
                                  BlocProvider.of<PostBloc>(context).add(SetReplyToEvent(comment));
                                },
                                child: Text("Reply", style: TextStyle(
                                  fontSize: width*0.038,
                                  color: Colors.teal,
                                  fontWeight: FontWeight.bold,)),
                              ),
                            ),
                            if (replies.isNotEmpty&&isRootComment)
                              GestureDetector(
                                onTap: () {
                                  if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                    showAppToast('Still connection lost', context);
                                    return;
                                  }
                                  BlocProvider.of<PostBloc>(context).add(ToggleCommentRepliesVisibilityEvent(comment.id));
                                },
                                child: Text(
                                  state.visibleReplies[comment.id]?? false ? "Hide Replies" : "Show Replies (${replies.length})",
                                  style: TextStyle(fontSize: width*0.038,
                                    color: Colors.teal,
                                    fontWeight: FontWeight.bold,),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (state.visibleReplies[comment.id]?? false)
                    Padding(
                      padding:  EdgeInsets.only(left: width*0.11),
                      child: Column(
                        children: replies
                            .map((r) =>  CommentTreeWidget(
                          mainFieldFocusNode: mainFieldFocusNode,
                          comment: r,
                          allComments: allComments,
                          controller: controller,
                          user: user,
                          postId: postId,
                        ))
                            .toList(),
                      ),
                    ),
                ],
              );
            },
          );
        } ,
      ),
    );
  }


}

