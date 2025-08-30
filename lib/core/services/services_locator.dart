
import 'package:get_it/get_it.dart';
import 'package:social_app/features/Authentication/Domain/useCase/get_user_data_use_case.dart';
import 'package:social_app/features/Authentication/Domain/useCase/log_out_use_case.dart';
import 'package:social_app/features/GetStarted/presentation/controller/get_started_bloc.dart';
import 'package:social_app/features/Home/presentation/controller/home_bloc.dart';
import 'package:social_app/features/Post/data/dataSource/comment_like_realtime_datasource.dart';
import 'package:social_app/features/Post/data/dataSource/comment_like_remote_data_source.dart';
import 'package:social_app/features/Post/data/dataSource/comment_remote_data_source.dart';
import 'package:social_app/features/Post/data/dataSource/like_realtime_datasource.dart';
import 'package:social_app/features/Post/data/dataSource/like_remote_data_source.dart';
import 'package:social_app/features/Post/data/dataSource/post_remote_data_source.dart';
import 'package:social_app/features/Post/data/dataSource/tag_remote_data_source.dart';
import 'package:social_app/features/Post/data/repository/comment_like_repository.dart';
import 'package:social_app/features/Post/data/repository/comment_repository.dart';
import 'package:social_app/features/Post/data/repository/like_repository.dart';
import 'package:social_app/features/Post/data/repository/post_repository.dart';
import 'package:social_app/features/Post/data/repository/tag_repository.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_like_repository.dart';
import 'package:social_app/features/Post/domain/repository/base_comment_repository.dart';
import 'package:social_app/features/Post/domain/repository/base_like_repository.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import 'package:social_app/features/Post/domain/repository/base_tag_repository.dart';
import 'package:social_app/features/Post/domain/useCases/add_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/add_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/add_tag_to_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/delete_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/delete_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/edite_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_comment_like_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_likes_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_posts_by_user_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/get_tag_id_by_name_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/is_user_like_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/is_user_like_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/like_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/like_post_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/listen_to__posts_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/stop_listening_to_Likes_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/stop_listening_to__posts_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/unlike_comment_use_case.dart';
import 'package:social_app/features/Post/domain/useCases/unlike_post_use_case.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/data/dataSource/post_real_time_service.dart';
import 'package:social_app/features/Profile/Data/dataSource/follow_real_time_service.dart';
import 'package:social_app/features/Profile/Data/dataSource/profile_remote_data_source.dart';
import 'package:social_app/features/Profile/Data/repository/profile_repository.dart';
import 'package:social_app/features/Profile/Domain/useCases/cancel_follow_request_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/get_friends_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/get_pending_requests_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/load_initial_follow_requests_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/load_initial_friend_ships_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/respond_to_follow_request_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/send_follow_request_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/un_subscribe_from_all_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/unfriend_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/update_profile_use_case.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_bloc.dart';
import 'package:social_app/features/Search/data/dataSource/remote_search_data_source.dart';
import 'package:social_app/features/Search/data/dataSource/search_local_data_source.dart';
import 'package:social_app/features/Search/data/repository/search_repository.dart';
import 'package:social_app/features/Search/domain/repository/base_search_repository.dart';
import 'package:social_app/features/Search/domain/usecases/clear_recent_search_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_posts_by_tag_id_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_posts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_recent_search_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_tags_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/remove_from_recent_search_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/remove_from_recent_tag_search_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/save_search_accounts_use_case.dart';
import 'package:social_app/features/Search/presentation/controller/search_bloc.dart';
import 'package:social_app/features/notifications/Data/dataSource/notification_real_time_service.dart';
import 'package:social_app/features/notifications/Data/dataSource/notification_remote_data_source.dart';
import 'package:social_app/features/notifications/Data/repository/notification_repository.dart';
import 'package:social_app/features/notifications/Domain/repository/base_notification_repository.dart';
import 'package:social_app/features/notifications/Domain/usecases/delete_notification_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/get_notification_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/load_initial_notifications_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/marks_notification_as_read_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/send_notification_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/subscribe_to_notifications_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/unsubscribe_notifications_use_case.dart';
import 'package:social_app/features/notifications/Presentations/controller/notification_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/Authentication/Data/dataSource/local_data_source.dart';
import '../../features/Authentication/Data/dataSource/remote_data_source.dart';
import '../../features/Authentication/Data/repository/authentication_repository.dart';
import '../../features/Authentication/Domain/repository/base_authentication_repository.dart';
import '../../features/Authentication/Domain/useCase/authenticate_with_biometrics_use_case.dart';
import '../../features/Authentication/Domain/useCase/clear_credentials_use_case.dart';
import '../../features/Authentication/Domain/useCase/email_password_sign_in_use_case.dart';
import '../../features/Authentication/Domain/useCase/email_verify_use_case.dart';
import '../../features/Authentication/Domain/useCase/forget_password_use_case.dart';
import '../../features/Authentication/Domain/useCase/get_stored_credentials_use_case.dart';
import '../../features/Authentication/Domain/useCase/google_sign_in_use_case.dart';
import '../../features/Authentication/Domain/useCase/is_biometric_supported_use_case.dart';
import '../../features/Authentication/Domain/useCase/resend_otp_email_use_case.dart';
import '../../features/Authentication/Domain/useCase/sign_up_use_case.dart';
import '../../features/Authentication/Domain/useCase/store_credentials_use_case.dart';
import '../../features/Authentication/Domain/useCase/verify_reset_password_use_case.dart';
import '../../features/Authentication/Presentation/controller/authentication_bloc.dart';
import '../../features/Post/domain/useCases/get_post_by_tag_use_case.dart';
import '../../features/Post/domain/useCases/listen_to_Likes_use_case.dart';
import '../../features/Post/domain/useCases/listen_to_comment_likes_use_case.dart';
import '../../features/Post/domain/useCases/stop_listening_to_comment_likes_use_case.dart';
import '../../features/Profile/Domain/repository/base_profile_repository.dart';
import '../../features/Search/domain/usecases/clear_recent_search_tags_use_case.dart';
import '../../features/Search/domain/usecases/get_recent_search_tags_use_case.dart';
import '../../features/Search/domain/usecases/save_search_tags_use_case.dart';

final sl=GetIt.instance;
class ServicesLocator {
  void init(){
    ///Bloc
    sl.registerFactory(()=>AuthenticationBloc(sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl()));
    sl.registerFactory(()=>GetStartedBloc());
    sl.registerFactory(()=>HomeBloc());
    sl.registerFactory(()=>PostBloc(sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl()));
    sl.registerFactory(()=>SearchBloc(sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl()));
    sl.registerFactory(()=>ProfileBloc(sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl(),sl()));
    sl.registerFactory(()=>NotificationBloc(sl(),sl(),sl(),sl(),sl(),sl()));
    ///UseCases
    ///Authentication
    sl.registerLazySingleton(()=>SignUpUseCase(sl()));
    sl.registerLazySingleton(()=>LogOutUseCase(sl()));
    sl.registerLazySingleton(()=>EmailVerifyUseCase(sl()));
    sl.registerLazySingleton(()=>ResendOtpEmailUseCase(sl()));
    sl.registerLazySingleton(()=>GoogleSignInUseCase(sl()));
    sl.registerLazySingleton(()=>EmailAndPasswordSignInUseCase(sl()));
    sl.registerLazySingleton(()=>ForgetPasswordUseCase(sl()));
    sl.registerLazySingleton(()=>VerifyResetPasswordUseCase(sl()));
    sl.registerLazySingleton(()=>StoreCredentialsUseCase(sl()));
    sl.registerLazySingleton(()=>IsBiometricSupportedUseCase(sl()));
    sl.registerLazySingleton(()=>ClearCredentialsUseCase(sl()));
    sl.registerLazySingleton(()=>GetStoredCredentialsUseCase(sl()));
    sl.registerLazySingleton(()=>AuthenticateWithBiometricsUseCase(sl()));
    sl.registerLazySingleton(()=>GetUserDataUseCase(sl()));
    ///Posts
    sl.registerLazySingleton(()=>AddPostUseCase(sl()));
    sl.registerLazySingleton(()=>EditePostUseCase(sl()));
    sl.registerLazySingleton(()=>DeletePostUseCase(sl()));
    sl.registerLazySingleton(()=>GetPostsByUserUseCase(sl()));
    sl.registerLazySingleton(()=>GetPostByTagUseCase(sl()));
    sl.registerLazySingleton(()=>GetTagIdByNameUseCase(sl()));
    sl.registerLazySingleton(()=>ListenToPostsUseCase(sl()));
    sl.registerLazySingleton(()=>StopListeningToPostsUseCase(sl()));
    sl.registerLazySingleton(()=>AddTagToPostUseCase(sl()));
    sl.registerLazySingleton(()=>LikePostUseCase(sl()));
    sl.registerLazySingleton(()=>UnlikePostUseCase(sl()));
    sl.registerLazySingleton(()=>GetLikesPostUseCase(sl()));
    sl.registerLazySingleton(()=>IsUserLikePostUseCase(sl()));
    sl.registerLazySingleton(()=>ListenToLikesUseCase(sl()));
    sl.registerLazySingleton(()=>StopListeningToLikesUseCase(sl()));
    ///Comments
    sl.registerLazySingleton(()=>AddCommentUseCase(sl()));
    sl.registerLazySingleton(()=>GetCommentUseCase(sl()));
    sl.registerLazySingleton(()=>DeleteCommentUseCase(sl()));
    sl.registerLazySingleton(()=>LikeCommentUseCase(sl()));
    sl.registerLazySingleton(()=>UnlikeCommentUseCase(sl()));
    sl.registerLazySingleton(()=>GetCommentLikeCountUseCase(sl()));
    sl.registerLazySingleton(()=>IsUserLikeCommentUseCase(sl()));
    sl.registerLazySingleton(()=>ListenToCommentLikesUseCase(sl()));
    sl.registerLazySingleton(()=>StopListeningToCommentLikesUseCase(sl()));
    ///Search
    sl.registerLazySingleton(()=>GetAccountsUseCase(sl()));
    sl.registerLazySingleton(()=>SaveSearchAccountsUseCase(sl()));
    sl.registerLazySingleton(()=>GetRecentSearchAccountsUseCase(sl()));
    sl.registerLazySingleton(()=>ClearRecentSearchAccountsUseCase(sl()));
    sl.registerLazySingleton(()=>RemoveFromRecentSearchAccountsUseCase(sl()));
    sl.registerLazySingleton(()=>GetPostsUseCase(sl()));
    sl.registerLazySingleton(()=>GetTagsUseCase(sl()));
    sl.registerLazySingleton(()=>SaveSearchTagsUseCase(sl()));
    sl.registerLazySingleton(()=>GetRecentSearchTagsUseCase(sl()));
    sl.registerLazySingleton(()=>ClearRecentSearchTagsUseCase(sl()));
    sl.registerLazySingleton(()=>RemoveFromRecentTagSearchUseCase(sl()));
    sl.registerLazySingleton(()=>GetPostsByTagIdUseCase(sl()));
    ///Profile&Notifications
    sl.registerLazySingleton(()=>UpdateProfileUseCase(sl()));
    sl.registerLazySingleton(()=>SendNotificationUseCase(sl()));
    sl.registerLazySingleton(()=>DeleteNotificationUseCase(sl()));
    sl.registerLazySingleton(()=>GetNotificationUseCase(sl()));
    sl.registerLazySingleton(()=>MarksNotificationAsReadUseCase(sl()));
    sl.registerLazySingleton(()=>LoadInitialNotificationsUseCase(sl()));
    sl.registerLazySingleton(()=>SubscribeToNotificationsUseCase(sl()));
    sl.registerLazySingleton(()=>UnsubscribeNotificationsUseCase(sl()));
    ///FollowRequest&&Friendships
    sl.registerLazySingleton(()=>SendFollowRequestUseCase(sl()));
    sl.registerLazySingleton(()=>CancelFollowRequestUseCase(sl()));
    sl.registerLazySingleton(()=>RespondToFollowRequestUseCase(sl()));
    sl.registerLazySingleton(()=>UnFriendUseCase(sl()));
    sl.registerLazySingleton(()=>GetPendingRequestsUseCase(sl()));
    sl.registerLazySingleton(()=>GetFriendsUseCase(sl()));
    sl.registerLazySingleton(()=>LoadInitialFollowRequestsUseCase(sl()));
    sl.registerLazySingleton(()=>LoadInitialFriendShipsUseCase(sl()));
    sl.registerLazySingleton(()=>UnSubscribeFromAllUseCase(sl()));


    ///Repository
    sl.registerLazySingleton<BaseAuthenticationRepository>(()=>AuthenticationRepository(sl(),sl()));
    sl.registerLazySingleton<BasePostRepository>(()=>PostRepository(sl()));
    sl.registerLazySingleton<BaseTagRepository>(()=>TagRepository(sl()));
    sl.registerLazySingleton<BaseLikeRepository>(()=>LikeRepository(sl()));
    sl.registerLazySingleton<BaseCommentRepository>(()=>CommentRepository(sl()));
    sl.registerLazySingleton<BaseCommentLikeRepository>(()=>CommentLikeRepository(sl()));
    sl.registerLazySingleton<BaseSearchRepository>(()=>SearchRepository(sl(),sl()));
    sl.registerLazySingleton<BaseProfileRepository>(()=>ProfileRepository(sl()));
    sl.registerLazySingleton<BaseNotificationRepository>(()=>NotificationRepository(sl()));
    ///Real Time Service
    sl.registerLazySingleton<PostRealtimeService>(
          () => PostRealtimeService(Supabase.instance.client),
    );
    sl.registerLazySingleton<LikeRealtimeService>(
          () => LikeRealtimeService(Supabase.instance.client),
    );
    sl.registerLazySingleton<CommentLikeRealtimeService>(
          () => CommentLikeRealtimeService(Supabase.instance.client),
    );
    sl.registerLazySingleton<NotificationRealtimeService>(
          () => NotificationRealtimeService(Supabase.instance.client),
    );
    sl.registerLazySingleton<FollowRealtimeService>(
          () => FollowRealtimeService(Supabase.instance.client),
    );
    ///Data Source
    sl.registerLazySingleton<BaseAuthenticationRemoteDataSource>(()=>AuthenticationRemoteDataSource());
    sl.registerLazySingleton<BaseTagRemoteDataSource>(()=>TagRemoteDataSource(Supabase.instance.client));
    sl.registerLazySingleton<BaseLocalDataSource>(()=>LocalDataSource());
    sl.registerLazySingleton<BaseSearchLocalDataSource>(()=>SearchLocalDataSource());
    sl.registerLazySingleton<BasePostRemoteDataSource>(() => PostRemoteDataSource(Supabase.instance.client, sl<PostRealtimeService>(),sl()),);
    sl.registerLazySingleton<BaseLikeRemoteDataSource>(() => LikeRemoteDataSource(Supabase.instance.client, sl<LikeRealtimeService>(),),);
    sl.registerLazySingleton<BaseCommentRemoteDataSource>(() => CommentRemoteDataSource(Supabase.instance.client,),);
    sl.registerLazySingleton<BaseSearchRemoteDataSource>(() => SearchRemoteDataSource(Supabase.instance.client,),);
    sl.registerLazySingleton<BaseUserRemoteDataSource>(() => UserRemoteDataSource(Supabase.instance.client,sl<FollowRealtimeService>()),);
    sl.registerLazySingleton<BaseCommentLikeRemoteDataSource>(()=>CommentLikeRemoteDataSource(Supabase.instance.client, sl<CommentLikeRealtimeService>()));
    sl.registerLazySingleton<BaseNotificationRemoteDataSource>(()=>NotificationRemoteDataSource(Supabase.instance.client, sl<NotificationRealtimeService>()));



  }

}