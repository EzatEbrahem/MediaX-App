import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Home/presentation/screens/home.dart';
import 'package:social_app/features/Post/domain/entities/post.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../../core/network/controller/connection_bloc.dart';

class EditePostScreen extends StatelessWidget {
  final Post post;
  final TextEditingController textController;

  EditePostScreen({super.key, required this.post})
      : textController = TextEditingController(text: post.content);

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<UserDataModel>('userBox');
    final user = box.get('user')!;

    return BlocListener<PostBloc, PostState>(
      listenWhen: (previous, current) => previous.postStates != current.postStates,
      listener: (context, state) {
        if (state.postStates == PostStates.edited) {
          showAppToast('Your post has been edited successfully.', context);
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => HomeScreen(index: 0)),
                  (route) => false);
        } else if (state.postStates == PostStates.error) {
          showAppToast('Failed to edit post. Try again.', context);
        }
      },
      child: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) => LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return Scaffold(
              backgroundColor: Theme.of(context).primaryColor,
              appBar: AppBar(
                centerTitle: true,
                backgroundColor: Theme.of(context).primaryColor,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(IconBroken.Arrow___Down, color: Colors.white, size: width * 0.065),
                ),
                title: Text(
                  'Edit Post',
                  style: TextStyle(color: Colors.white, fontSize: width * 0.046, fontWeight: FontWeight.bold),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      final content = textController.text.trim();

                      if (content.isEmpty && post.imageUrl!.isEmpty) {
                        showAppToast('Post is empty. Write something.', context);
                        return;
                      }

                      if (!context.read<ConnectionBlocs>().state.isConnected) {
                        showAppToast('Connection is lost', context);
                        return;
                      }
                      context.read<PostBloc>().add(EditPostEvent(
                        postId: post.id,
                        content: content,
                      ));
                    },
                    child: Text(
                      'Edit',
                      style: TextStyle(color: Colors.white70, fontSize: width * 0.037, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              body: Padding(
                padding: EdgeInsets.only(top: width * 0.035),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: height * 0.025, horizontal: width * 0.06),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(width * 0.08))),
                  child: SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(right: width * 0.04),
                              child: CircleAvatar(
                                backgroundImage: NetworkImage(user.profile),
                                radius: width * 0.065,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.name,
                                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: width * 0.043)),
                                  Text('Public',
                                      style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: width * 0.032)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: height * 0.01),
                        TextFormField(
                          controller: textController,
                          maxLines: null,
                          style: TextStyle(fontSize: width * 0.037),
                          cursorColor: Colors.black,
                          decoration: InputDecoration(
                            hintText: 'What is on your mind ...',
                            hintStyle: TextStyle(fontSize: width * 0.037, color: Colors.grey),
                            border: InputBorder.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
