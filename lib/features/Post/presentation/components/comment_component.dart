import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Post/presentation/components/comment_skeleton.dart';
import 'package:social_app/shared/widget/icon_broken.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Post/presentation/components/comment_tree_widget.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/features/notifications/Domain/entities/notification_entity.dart';
import 'package:social_app/features/notifications/Presentations/controller/notification_bloc.dart';
import 'package:social_app/shared/widget/base_screen.dart';
import '../../../../core/network/controller/connection_bloc.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../../../notifications/Presentations/controller/notification_events.dart';
import '../../domain/entities/post.dart';

class CommentComponent extends StatelessWidget {
  final Post post;
  final UserData user;
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _mainFocusNode = FocusNode();

  CommentComponent({
    super.key,
    required this.post,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
        onInit: () {
          context.read<PostBloc>()
            ..add(GetCommentsFromPostEvent(post.id))..add(SetReplyToEvent(null)) ;
        },
        onDispose: (){

        },
        builder: (context) =>  BlocListener<PostBloc,PostState>(
          listenWhen:(previous, current) => previous.replyTo?.id!=current.replyTo?.id,
          listener: (context, state) {
            if(state.commentStates==CommentStates.reply){
              _ctrl.selection = TextSelection.fromPosition(
                TextPosition(offset: _ctrl.text.length),
              );
              FocusScope.of(context).requestFocus(_mainFocusNode);
            }
          },
          child:BlocBuilder<PostBloc, PostState>(
            buildWhen: (previous, current) =>previous.commentStates!=current.commentStates||previous.replyTo!=current.replyTo,
            builder: (context, state) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final width =constraints.maxWidth;
                  final height =constraints.maxHeight;
                  return DraggableScrollableSheet(
                    expand: false,
                    initialChildSize:0.90,
                    minChildSize: 0.90,
                    maxChildSize: 0.90,
                    builder: (_, controller) => AnimatedPadding(
                      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                      duration:  Duration(milliseconds: 300),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(width*0.05),
                        ),
                        child: Padding(
                          padding:  EdgeInsets.symmetric(vertical: height*0.02,horizontal: width*0.04),
                          child: Column(
                            children: [
                              Container(
                                height: height*0.0045,
                                width: width*0.15,
                                margin: EdgeInsets.only(bottom: height*0.01),
                                decoration: BoxDecoration(
                                  color: Colors.grey,
                                  borderRadius: BorderRadius.circular(width*0.08),
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("Comments (${state.comments[post.id]?.length})",style: TextStyle(
                                      fontSize: width*0.041,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold
                                  ),),
                                  Spacer(),
                                  IconButton(
                                    icon: Icon(Icons.close,size: width*0.06,color: Colors.black,),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                              Divider(),
                              if(state.comments[post.id]!.isNotEmpty)...[
                                Expanded(child: ListView(
                                  controller: controller,
                                  children:  state.comments[post.id]!.where((c) => c.parentCommentId == null)
                                      .map((comment) =>CommentTreeWidget(
                                    mainFieldFocusNode: _mainFocusNode,
                                    comment: comment,
                                    allComments:  state.comments[post.id],
                                    user: user,
                                    controller: _ctrl,
                                    postId: post.id,
                                  )).toList(),
                                ) ),
                              ] else if(state.commentStates==CommentStates.loading)...[
                                Expanded(child: CommentSkeletonList(width: width, height: height)),
                              ]else if(state.comments[post.id]!.isEmpty)...[
                                Expanded(
                                  child: ListView(
                                    children:[ Padding(
                                      padding:  EdgeInsets.only(bottom: height*0.1),
                                      child: SizedBox(
                                        width:width,
                                        height:height*0.5,
                                        child: Image.asset(
                                          "assets/no_comments.jpg",
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),]
                                  ),
                                )
                              ]
                              ,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (state.commentStates==CommentStates.reply)...[
                                    Row(
                                      children: [
                                        Text(
                                          'Replying to ${state.replyTo?.user?.name ?? 'User'}',
                                          style: TextStyle(color: Colors.teal, fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {

                                            context.read<PostBloc>().add(SetReplyToEvent(null));
                                            _mainFocusNode.unfocus();
                                            _ctrl.clear();
                                          },
                                          child: const Text(
                                            'Cancel Reply',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  Divider(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Padding(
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
                                      Expanded(
                                        child: Container(
                                          height: height * 0.06,
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.grey[600]!),
                                            borderRadius:
                                            BorderRadius.circular(width * 0.08),
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.only(
                                              left: width * 0.04,
                                              right: width * 0.04,),
                                            child: TextField(
                                              cursorColor: Colors.black,
                                              style: TextStyle(color: Colors.black,fontSize: width*0.04,fontWeight: FontWeight.bold),
                                              focusNode: _mainFocusNode,
                                              keyboardType: TextInputType.text,
                                              controller: _ctrl,
                                              decoration: InputDecoration(
                                                border:InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                hintStyle: TextStyle(color: Colors.grey),
                                                hintText: state.commentStates!=CommentStates.reply
                                                    ? 'Add a comment...'
                                                    : 'Reply to ${state.replyTo?.user!.name}...',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        padding: EdgeInsets.only(left: width*0.04),
                                        icon: Icon(IconBroken.send_, color: Colors.teal,size: width*0.08,),
                                        onPressed: () {
                                          if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                            showAppToast('Still connection lost', context);
                                            return;
                                          }
                                          final txt = _ctrl.text.trim();
                                          if (txt.isEmpty) {
                                            return;
                                          } else{
                                            context.read<PostBloc>().add(AddCommentToPostEvent(post.id, txt, commentParentId: state.replyTo?.id));
                                            final isReply = state.replyTo != null;
                                            final receiverId = isReply ? state.replyTo!.user!.userId :post.userId;

                                            if (receiverId != user.userId) {
                                              context.read<NotificationBloc>().add(
                                                SendNotificationEvent(
                                                  NotificationEntity(
                                                    id: '',
                                                    senderId: user.userId,
                                                    receiverId: receiverId,
                                                    postId: post.id,
                                                    type: isReply ? NotificationType.mention : NotificationType.commentPost,
                                                    isRead: false,
                                                    createdAt: DateTime.now(),
                                                    commentId:  state.replyTo?.id,
                                                  ),
                                                ),
                                              );
                                            }
                                            context.read<PostBloc>().add(SetReplyToEvent(null));
                                            _ctrl.clear();

                                          }

                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ));
  }
}