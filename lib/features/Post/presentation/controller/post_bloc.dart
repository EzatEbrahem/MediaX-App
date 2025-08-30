import 'dart:async';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Post/data/dataSource/like_realtime_datasource.dart';
import 'package:social_app/features/Post/domain/entities/comment.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_repository.dart';
import 'package:social_app/features/Post/domain/useCases/add_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/edite_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_comment_like_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_likes_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_post_by_tag_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_tag_id_by_name_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/is_user_like_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/is_user_like_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/like_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/like_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/listen_to_Likes_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/stop_listening_to_Likes_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/unlike_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/unlike_post_use_case.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/features/notifications/Domain/usecases/delete_notification_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/send_notification_use_case.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../notifications/Domain/entities/notification_entity.dart';
import '../../data/dataSource/comment_like_realtime_datasource.dart';
import '../../domain/useCases/add_post_use_case.dart';
import '../../domain/useCases/delete_post_use_case.dart';
import '../../domain/useCases/get_posts_by_user_use_case.dart';
import '../../domain/useCases/listen_to__posts_use_case.dart';
import '../../domain/useCases/listen_to_comment_likes_use_case.dart';
import '../../domain/useCases/stop_listening_to__posts_use_case.dart';
import '../../data/dataSource/post_real_time_service.dart';
import '../../domain/useCases/stop_listening_to_comment_likes_use_case.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final AddPostUseCase addPostUseCase;
  final DeletePostUseCase deletePostUseCase;
  final GetPostsByUserUseCase getPostsByUserUseCase;
  final ListenToPostsUseCase listenUseCase;
  final StopListeningToPostsUseCase stopUseCase;
  final LikePostUseCase likePostUseCase;
  final UnlikePostUseCase unlikePostUseCase;
  final GetLikesPostUseCase getLikesPostUseCase;
  final IsUserLikePostUseCase isUserLikePostUseCase;
  final ListenToLikesUseCase listenToLikesUseCase;
  final StopListeningToLikesUseCase stopListeningToLikesUseCase;
  final AddCommentUseCase addCommentUseCase;
  final GetCommentUseCase getCommentUseCase;
  final LikeCommentUseCase likeCommentUseCase;
  final UnlikeCommentUseCase unlikeCommentUseCase;
  final GetCommentLikeCountUseCase getCommentLikeCountUseCase;
  final IsUserLikeCommentUseCase isUserLikeCommentUseCase;
  final ListenToCommentLikesUseCase listenToCommentLikesUseCase;
  final StopListeningToCommentLikesUseCase stopListeningToCommentLikesUseCase;
  final GetPostByTagUseCase getPostByTagUseCase;
  final GetTagIdByNameUseCase getTagIdByNameUseCase;
  final SendNotificationUseCase sendNotificationUseCase;
  final DeleteNotificationUseCase deleteNotificationUseCase;
  final EditePostUseCase editePostUseCase;

  Timer? _postTimesTimer;
  final Set<String> _subscribedLikePostIds = {};
  final Set<String> _subscribedCommentLikeCommentIds = {};
  PostBloc(
      this.addPostUseCase,
      this.deletePostUseCase,
      this.getPostsByUserUseCase,
      this.listenUseCase,
      this.stopUseCase, this.likePostUseCase, this.unlikePostUseCase,
      this.getLikesPostUseCase, this.isUserLikePostUseCase, this.listenToLikesUseCase,
      this.stopListeningToLikesUseCase, this.addCommentUseCase, this.getCommentUseCase,
      this.likeCommentUseCase, this.unlikeCommentUseCase,
      this.getCommentLikeCountUseCase, this.isUserLikeCommentUseCase,
      this.listenToCommentLikesUseCase, this.stopListeningToCommentLikesUseCase,
      this.getTagIdByNameUseCase, this.getPostByTagUseCase,
      this.sendNotificationUseCase, this.deleteNotificationUseCase,
      this.editePostUseCase,
      ) : super(PostState()) {
    ///post
    on<AddPostEvent>((event, emit) async {
      final result = await addPostUseCase(event.content, event.postImage);
      result.fold(
            (l) => emit(state.copyWith(
          postStates: PostStates.error,
          postErrorMessage: l.message,
        )),
            (r) {
             emit(state.copyWith(
          postStates: PostStates.posted,
          postErrorMessage: '',
          imagePostStates: ImagePostStates.initial,
          removeImage: true,
          selectedPostImage: null,
        ));
             add(StartFeedRealtimeEvent());},
      );
    });

    on<EditPostEvent>((event, emit) async {
      final result = await editePostUseCase(event.content, event.postId);
      result.fold(
            (l) => emit(state.copyWith(
          postStates: PostStates.error,
          postErrorMessage: l.message,
        )),
            (r) {
          emit(state.copyWith(
            postStates: PostStates.edited,
            postErrorMessage: '',

          ));
         },
      );
    });
    on<DeletePostEvent>((event, emit) async {
      final result = await deletePostUseCase(event.postId, NoParameters());
      result.fold(
            (l) => emit(state.copyWith(
          postStates: PostStates.error,
          postErrorMessage: l.message,
        )),
            (r) {
             emit(state.copyWith(
          postStates: PostStates.deleted,
          postErrorMessage: '',
                posts: state.posts.where((p) => p.id != event.postId).toList(),
                postsProfile: state.postsProfile.where((p) => p.id != event.postId).toList(),

              ));

            }
      );
    });
    on<GetPostsByUserEvent>((event, emit) async {
      emit(state.copyWith(postStates: PostStates.loading, postErrorMessage: ''));
      final result = await getPostsByUserUseCase(event.userId, NoParameters());
      result.fold(
            (l) => emit(state.copyWith(
          postStates: PostStates.error,
          postErrorMessage: l.message,
        )),
            (r) { emit(state.copyWith(
          postStates: PostStates.getByUser,
          posts: r,
          postErrorMessage: '',
        ));

              },
      );
    });
    on<GetPostsProfileEvent>((event, emit) async {
      emit(state.copyWith(postStates: PostStates.loading, postErrorMessage: '',postsProfile: []));
      final result = await getPostsByUserUseCase(event.userId, NoParameters());
      result.fold(
            (l) => emit(state.copyWith(
          postStates: PostStates.error,
          postErrorMessage: l.message,
        )),
            (r) {
              emit(state.copyWith(
          postStates: PostStates.getByUser,
          postsProfile: r,
          postErrorMessage: '',
        ));
        },
      );
    });
    on<SelectImageForPostEvent>((event, emit) async {
      emit(state.copyWith(imagePostStates: ImagePostStates.loading, selectedPostImage: null));
      final ImagePicker picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        emit(state.copyWith(
          imagePostStates: ImagePostStates.selected,
          selectedPostImage: File(pickedFile.path),
        ));
      } else {
        emit(state.copyWith(imagePostStates: ImagePostStates.error, selectedPostImage: null));
      }
    });
    on<RemoveImageForPostEvent>((event, emit) async {
      emit(state.copyWith(
        imagePostStates: ImagePostStates.removed,
        selectedPostImage: null,
        removeImage: true,
      ));
    });
    on<StartFeedRealtimeEvent>((event, emit) async {
      emit(state.copyWith(postStates: PostStates.loading));

      final result=await listenUseCase((post, action) {
        add(PostChangedEvent(post, action));
      }, NoParameters());
      result.fold(
            (l) => emit(state.copyWith(postStates: PostStates.error)),
            (r) => emit(state.copyWith(postStates: PostStates.getAll)),
      );

    });

    on<StopFeedRealtimeEvent>((event, emit) async {
      await stopUseCase(NoParameters(), NoParameters());
      _postTimesTimer?.cancel();
    });

    on<PostChangedEvent>((event, emit) {
      final updatedPosts = [...state.posts];
      final updatedPostsProfile = [...state.postsProfile];
      final existingIndex = updatedPosts.indexWhere((p) => p.id == event.post.id);
      final existingIndexProfile = updatedPostsProfile.indexWhere((p) => p.id == event.post.id);
      switch (event.action) {
        case PostRealtimeAction.initial:
          final exists = updatedPosts.any((p) => p.id == event.post.id);
          final existsProfile = updatedPostsProfile.any((p) => p.id == event.post.id);
          if (!exists) updatedPosts.add(event.post);
          if (!existsProfile) updatedPostsProfile.add(event.post);
          break;
        case PostRealtimeAction.inserted:
          if (existingIndex == -1||existingIndexProfile==-1) {
            updatedPosts.insert(0, event.post);
            updatedPostsProfile.insert(0, event.post);
          }
          break;
        case PostRealtimeAction.updated:
          if (existingIndex != -1||existingIndexProfile!=-1) {
            updatedPosts[existingIndex] = event.post;
            updatedPostsProfile[existingIndexProfile] = event.post;
          } else {
            updatedPosts.insert(0, event.post);
            updatedPostsProfile.insert(0, event.post);
          }
          break;
        case PostRealtimeAction.deleted:
          if (existingIndex != -1||existingIndexProfile!=-1) {
            updatedPosts.removeAt(existingIndex);
            updatedPostsProfile.removeAt(existingIndexProfile);
          }
          break;
      }

      updatedPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      updatedPostsProfile.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      emit(state.copyWith(posts: updatedPosts,postsProfile: updatedPostsProfile,));
    });

    on<UpdatePostTimesEvent>(_onUpdatePostTimes);
    on<GetPostsByTagIdEvent>((event, emit) async {
      emit(state.copyWith(viewPostStates: ViewPostStates.loading));
      final result = await getPostByTagUseCase(event.tagId,NoParameters());
      result.fold(
            (l) => emit(state.copyWith(postErrorMessage: l.message, viewPostStates: ViewPostStates.error)),
            (r) {
          emit(state.copyWith(postsByTag: r, viewPostStates: ViewPostStates.viewed));
        },
      );
    });
    on<ClearViewPostsTagEvent>((event, emit) async {
      emit(state.copyWith(viewPostStates: ViewPostStates.initial));
    });
    on<GetTagIdByNameEvent>((event, emit) async {
      final result = await getTagIdByNameUseCase(event.tag,NoParameters());
      result.fold(
            (l) => emit(state.copyWith(postErrorMessage: l.message, postStates: PostStates.error)),
            (r) { emit(state.copyWith(tagId: r, postStates: PostStates.getTagId),);
        add(GetPostsByTagIdEvent(r));},
      );

    });

    _postTimesTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) => add(_generateUpdatePostTimesEvent()),
    );
    ///like post
    on<LikePostEvent>((event, emit) async {
      final result=await likePostUseCase(event.post.id, event.userId);
      final updatedLikes = List<UserData>.from(state.userLikes[event.post.id] ?? []);
      final alreadyLiked = updatedLikes.any((u) => u.userId == event.user.userId);
      if (!alreadyLiked) {
        updatedLikes.add(event.user);
      }
      result.fold(
              (l)=>emit(state.copyWith(postStates:PostStates.error,postErrorMessage: l.message)),
              (r)async{
                emit(state.copyWith(
                  isLiked: {...state.isLiked, event.post.id: true},
                  userLikes: {...state.userLikes, event.post.id: updatedLikes},
                ));
                add(StartLikeRealtimeEvent(event.post.id, event.user));
                if(event.user.userId!=event.post.userId){
                  await sendNotificationUseCase(NotificationEntity(
                    senderId: event.user.userId,
                    receiverId: event.post.userId,
                    type: NotificationType.likePost,
                    postId: event.post.id,
                    commentId: null,
                    createdAt: DateTime.now(),
                    id: '',
                    isRead: false,
                  ),NoParameters());
                }
              }

      );

    });

    on<UnlikePostEvent>((event, emit) async {
      final result=await unlikePostUseCase(event.post.id, event.userId);
      final updatedLikes = List<UserData>.from(state.userLikes[event.post.id] ?? []);
      updatedLikes.removeWhere((u) => u.userId == event.user.userId);
      result.fold(
              (l)=>emit(state.copyWith(postStates:PostStates.error,postErrorMessage: l.message)),
              (r)async{
                emit(state.copyWith(
                  isLiked: {...state.isLiked, event.post.id: false},
                  userLikes: {...state.userLikes, event.post.id: updatedLikes},
                ));
                add(StartLikeRealtimeEvent(event.post.id, event.user));
                if(event.user.userId!=event.post.userId){
                  await deleteNotificationUseCase(event.user.userId,event.post.id);
                }
              });
          }
      );


    on<IsUserLikePostEvent>((event, emit) async {
      final result = await isUserLikePostUseCase(event.postId, event.userId);
      result.fold(
            (l) => emit(state.copyWith(postErrorMessage: l.message)),
            (r) => emit(state.copyWith(
          isLiked: {...state.isLiked, event.postId: r},
        )),
      );
    });

    on<GetLikesEvent>((event, emit) async {
      final result = await getLikesPostUseCase(event.postId, NoParameters());
      result.fold(
            (l) => emit(state.copyWith(postErrorMessage: l.message)),
            (r) => emit(state.copyWith(
          userLikes: {...state.userLikes, event.postId: r},
        )),
      );
    });
    on<StartLikeRealtimeEvent>((event, emit) async {
      if (_subscribedLikePostIds.contains(event.postId)) {
        return;
      }

      _subscribedLikePostIds.add(event.postId);

      listenToLikesUseCase(event.postId, ({
        required postId,
        required likes,
        required action,
      }) {
        add(UpdateLikesFromRealtimeEvent(
          postId: postId,
          likes: likes,
          currentUser: event.currentUser, action: action,
        ));
      });
    });
    on<UpdateLikesFromRealtimeEvent>((event, emit) {
      final updatedUserLikes = {...state.userLikes};
      final updatedIsLiked = {...state.isLiked};

      switch (event.action) {
        case LikeRealtimeAction.initial:
          updatedUserLikes[event.postId] = event.likes;
          updatedIsLiked[event.postId] = event.likes.any((u) => u.userId == event.currentUser.userId);
          break;

        case LikeRealtimeAction.inserted:
          updatedUserLikes[event.postId] = event.likes;
          updatedIsLiked[event.postId] = event.likes.any((u) => u.userId == event.currentUser.userId);
          break;

        case LikeRealtimeAction.deleted:
          updatedUserLikes[event.postId] = event.likes;
          updatedIsLiked[event.postId] = event.likes.any((u) => u.userId == event.currentUser.userId);
          break;
      }

      emit(state.copyWith(
        userLikes: updatedUserLikes,
        isLiked: updatedIsLiked,
      ));
    });
    on<StopListeningToLikesEvent>((event, emit) {
      stopListeningToLikesUseCase(event.postId,NoParameters());
      _subscribedLikePostIds.remove(event.postId);
    });
    ///comment
    on<AddCommentToPostEvent>((event, emit) async {
      emit(state.copyWith(clearReplyTo: true));
      final result = await addCommentUseCase(CommentParameters(postId: event.postId, comment: event.comment,commentParentId: event.commentParentId),NoParameters());
      result.fold(
            (l) => emit(state.copyWith(
              commentStates: CommentStates.error,
          commentErrorMessage: l.message,
        )),
            (r) {
              final updatedComments = List<Comment>.from(state.comments[event.postId] ?? []);
              updatedComments.add(r);

              emit(state.copyWith(
              commentStates:CommentStates.commented,
              commentErrorMessage: '',
                clearReplyTo: true,
                comments:{...state.comments,event.postId:updatedComments}
              ),);
              add(GetCommentsFromPostEvent(event.postId));
              },
      );
    });
    on<GetCommentsFromPostEvent>((event, emit) async {
      emit(state.copyWith(clearReplyTo: true));
      emit(state.copyWith(commentStates: CommentStates.loading, commentErrorMessage: '',));
      final result = await getCommentUseCase(event.postId,NoParameters());
      result.fold(
            (l) => emit(state.copyWith(
          commentStates: CommentStates.error,
          commentErrorMessage: l.message,
        )),
            (r) => emit(state.copyWith(
          commentStates:CommentStates.getComments,
               commentErrorMessage: '',
              comments: {...state.comments,event.postId: r },
        )),
      );
    });
    on<SetReplyToEvent>((event, emit) {
      if(event.comment==null){
      emit(state.copyWith( commentStates:CommentStates.mainComment,clearReplyTo: true));
      }else{
        emit(state.copyWith(commentStates:CommentStates.reply,replyTo: event.comment,clearReplyTo: false));
      }

    });
    on<ToggleCommentRepliesVisibilityEvent>((event, emit) {
      final current = state.visibleReplies[event.commentId] ?? false;
      emit(state.copyWith(
        visibleReplies: {
          ...state.visibleReplies,
          event.commentId: !current,
        },
      ));
    });
    /// like comment
    on<LikeCommentEvent>((event, emit) async {
      await likeCommentUseCase(event.commentId, event.userId);
      final updatedLikes = List<UserData>.from(state.userLikesComment[event.commentId] ?? []);

      final alreadyLiked = updatedLikes.any((u) => u.userId == event.user.userId);
      if (!alreadyLiked) {
        updatedLikes.add(event.user);
      }
      emit(state.copyWith(
        isLiked: {...state.isLikedComment, event.commentId: true},
        userLikes: {...state.userLikesComment, event.commentId: updatedLikes},
      ));
    });

    on<UnlikeCommentEvent>((event, emit) async {
      await unlikeCommentUseCase(event.commentId, event.userId);
      final updatedLikes = List<UserData>.from(state.userLikesComment[event.commentId] ?? []);
      updatedLikes.removeWhere((u) => u.userId == event.user.userId);
      emit(state.copyWith(
        isLiked: {...state.isLikedComment, event.commentId: false},
        userLikes: {...state.userLikesComment, event.commentId: updatedLikes},
      ));
    });

    on<IsUserLikedCommentEvent>((event, emit) async {
      final result = await isUserLikeCommentUseCase(event.commentId, event.userId);
      result.fold(
            (l) => emit(state.copyWith(postErrorMessage: l.message)),
            (r) => emit(state.copyWith(
          isLiked: {...state.isLikedComment, event.commentId: r},
        )),
      );
    });

    on<GetCommentLikesEvent>((event, emit) async {
      final result = await getCommentLikeCountUseCase(event.commentId, NoParameters());
      result.fold(
            (l) => emit(state.copyWith(postErrorMessage: l.message)),
            (r) => emit(state.copyWith(
          userLikes: {...state.userLikesComment, event.commentId: r},
        )),
      );
    });
    on<StartCommentLikeRealtimeEvent>((event, emit) async {
      if (_subscribedLikePostIds.contains(event.commentId)) {
        return;
      }

      _subscribedCommentLikeCommentIds.add(event.commentId);

      listenToCommentLikesUseCase(event.commentId, ({
        required commentId,
        required likes,
        required action,
      }) {
        add(UpdateCommentLikesFromRealtimeEvent(
          commentId: commentId,
          likes: likes,
          currentUser: event.currentUser, action: action,
        ));
      });
    });
    on<UpdateCommentLikesFromRealtimeEvent>((event, emit) {
      final updatedUserLikes = {...state.userLikesComment};
      final updatedIsLiked = {...state.isLikedComment};

      switch (event.action) {
        case CommentLikeRealtimeAction.initial:
          updatedUserLikes[event.commentId] = event.likes;
          updatedIsLiked[event.commentId] = event.likes.any((u) => u.userId == event.currentUser.userId);
          break;

        case CommentLikeRealtimeAction.inserted:
          updatedUserLikes[event.commentId] = event.likes;
          updatedIsLiked[event.commentId] = event.likes.any((u) => u.userId == event.currentUser.userId);
          break;

        case CommentLikeRealtimeAction.deleted:
          updatedUserLikes[event.commentId] = event.likes;
          updatedIsLiked[event.commentId] = event.likes.any((u) => u.userId == event.currentUser.userId);
          break;

      }

      emit(state.copyWith(
        userLikesComment: updatedUserLikes,
        isLikedComment: updatedIsLiked,
      ));
    });
    on<StopListeningToCommentLikesEvent>((event, emit) {
      stopListeningToCommentLikesUseCase(event.commentId,NoParameters());
      _subscribedCommentLikeCommentIds.remove(event.commentId);
    });




  }

  UpdatePostTimesEvent _generateUpdatePostTimesEvent() {
    final Map<String, String> updatedTimes = {
      for (var post in state.posts)
        post.id: timeago.format(
          post.createdAt,
          locale: 'en_custom',
          allowFromNow: true,
        )
    };
    return UpdatePostTimesEvent(updatedTimes);
  }

  void _onUpdatePostTimes(UpdatePostTimesEvent event, Emitter<PostState> emit) {
    emit(state.copyWith(postTimes: event.postTimes));
  }

  @override
  Future<void> close() {
    _postTimesTimer?.cancel();
    return super.close();
  }
}
