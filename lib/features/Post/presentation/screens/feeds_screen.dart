import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/core/network/controller/connection_state.dart';
import 'package:social_app/features/Post/data/models/post_model.dart';
import 'package:social_app/features/Post/presentation/components/post_skeleton.dart';
import 'package:social_app/features/Post/presentation/screens/view_posts_by_tag_screen.dart';
import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/base_screen.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../data/models/offline_post_model.dart';
import '../components/post_component.dart';
import '../controller/post_bloc.dart';
import '../controller/post_events.dart';
import '../controller/post_states.dart';

class FeedsScreen extends StatelessWidget {
   const FeedsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<UserDataModel>('userBox');
    final offlineBox = Hive.box<OfflinePostModel>('offline_posts');
    final user = box.get('user')!;
    final postBloc = BlocProvider.of<PostBloc>(context);
    return BlocListener<ConnectionBlocs,ConnectionStates>(
      listenWhen: (previous, current) => previous.isConnected!=current.isConnected,
      listener: (context, state) {
        if (!state.isConnected) {
          showAppToast('lost connection', context);
        }
      },
      child: BlocBuilder<ConnectionBlocs,ConnectionStates>(
        builder: (context, state) {
          if (!state.isConnected) {
            final offlinePosts = offlineBox.values.toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
              return LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Card(
                          elevation: 6,
                          shadowColor: Colors.black,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          child: Stack(
                            alignment: AlignmentDirectional.bottomCenter,
                            children: [
                              Image.asset(
                                'assets/feeds.png',
                                fit: BoxFit.fill,
                                height: height * 0.31,
                                width: double.infinity,
                              ),
                              Padding(
                                padding: EdgeInsets.only(bottom: height * 0.017),
                                child: Text(
                                  'Communicate with friends',
                                  style: TextStyle(
                                    fontSize: width * 0.04,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black,
                                        blurRadius: 6,
                                        offset: Offset(0, 6),
                                      )
                                    ],
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (offlinePosts.isEmpty)...[
                            Padding(
                            padding:  EdgeInsets.only(top: height*0.03),
                            child: SizedBox(
                            width:width,
                            height:height*0.6,
                            child: Image.asset(
                            "assets/no_posts.jpg",
                            fit: BoxFit.cover,
                            ),
                            ),
                            ),
                        ]else...[
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final offlinePost = offlinePosts[index];
                              return PostComponent(
                                key: ValueKey(offlinePost.id),
                                user: user,
                                width: width,
                                height: height,
                                context: context,
                                post: PostModel.toPostEntity(offlinePost),
                                likesCount: offlinePost.likesCount,
                                commentsCount: offlinePost.commentsCount,
                              );
                            },
                            separatorBuilder: (context, index) =>
                                SizedBox(height: height * 0.03),
                            itemCount: offlinePosts.length,
                          ),
                        ]

                      ],
                    ),
                  );
                },
              );
          }
          return  BaseScreen(
            onInit: () {
              postBloc.add(StartFeedRealtimeEvent());

            },
            onDispose: () {
              postBloc.add(StopFeedRealtimeEvent());
            }
            ,
            builder: (context) {
              return BlocListener<PostBloc, PostState>(
                listenWhen:(previous, current) => previous.viewPostStates!=current.viewPostStates||previous.posts != current.posts||previous.postStates!=current.postStates,
                listener: (context, state) async {
                  if (state.postStates == PostStates.getAll && state.posts.isNotEmpty) {
                    await offlineBox.clear();
                    for (var post in state.posts) {
                      final likesCount = state.userLikes[post.id]?.length ?? 0;
                      final commentsCount = state.comments[post.id]?.length ?? 0;
                      offlineBox.put(post.id, OfflinePostModel.fromEntity(PostModel.toPostOfflineEntity(post, likesCount, commentsCount)));
                    }
                  }
                  if(state.postStates==PostStates.deleted){
                    showAppToast('Post deleted successfully', context);
                  }
                  if(state.viewPostStates==ViewPostStates.viewed){
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ViewPostsByTagScreen(),
                      ),
                    );
                  }
                },
                child: BlocBuilder<PostBloc, PostState>(
                  buildWhen: (previous, current) =>
                  previous.posts != current.posts||previous.postStates!=current.postStates,
                  builder: (context, state) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final height = constraints.maxHeight;
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Card(
                                elevation: 6,
                                shadowColor: Colors.black,
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: Stack(
                                  alignment: AlignmentDirectional.bottomCenter,
                                  children: [
                                    Image.asset(
                                      'assets/feeds.png',
                                      fit: BoxFit.fill,
                                      height: height * 0.31,
                                      width: double.infinity,
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(bottom: height * 0.017),
                                      child: Text(
                                        'Communicate with friends',
                                        style: TextStyle(
                                          fontSize: width * 0.04,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black,
                                              blurRadius: 6,
                                              offset: const Offset(0, 6),
                                            )
                                          ],
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (state.postStates==PostStates.getAll&&state.posts.isNotEmpty) ...[
                                Padding(
                                  padding:
                                  EdgeInsets.symmetric(vertical: height * 0.01),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, index) {
                                      final post = state.posts[index];
                                      final likesCount = state.userLikes[post.id]?.length ?? 0;
                                      final commentsCount = state.comments[post.id]?.length ?? 0;
                                      return PostComponent(key:ValueKey(state.posts[index].id),user: user,
                                        width: width,
                                        height: height,
                                        context: context,
                                        post: state.posts[index],
                                        likesCount:likesCount ,
                                        commentsCount: commentsCount,
                                      );
                                    },
                                    separatorBuilder: (context, index) =>
                                        SizedBox(height: height * 0.03),
                                    itemCount: state.posts.length,
                                  ),
                                ),
                              ] else if(state.postStates==PostStates.loading) ...[
                                ListView.separated(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: 6,
                                  separatorBuilder: (context, index) => SizedBox(height: height * 0.02),
                                  itemBuilder: (context, index) => PostSkeleton(width: width, height: height),
                                ),
                              ]else if(state.postStates==PostStates.getAll&&state.posts.isEmpty)...[
                                Padding(
                                  padding:  EdgeInsets.only(top: height*0.03),
                                  child: SizedBox(
                                    width:width,
                                    height:height*0.6,
                                    child: Image.asset(
                                      "assets/no_posts.jpg",
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )

                              ]
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
          );
        } ,
      ),
    );
  }
}
