import 'package:social_app/features/Authentication/Data/models/user_model.dart';
import 'package:social_app/features/Post/data/dataSource/like_realtime_datasource.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';

abstract class BaseLikeRemoteDataSource {
  Future<void> likePost(String postId, String userId);
  Future<void> unlikePost(String postId, String userId);
  Future<List<UserDataModel>> getUsersLike(String postId);
  Future<bool> isPostLiked(String postId, String userId);
  Future<void> listenToLikesChanges(String postId, LikeChangeCallback onChange);
  Future<void> cancelLikeSubscription(String postId);

}
class LikeRemoteDataSource extends BaseLikeRemoteDataSource{
  final SupabaseClient client;
  final LikeRealtimeService likeRealtimeService;


  LikeRemoteDataSource(this.client, this.likeRealtimeService);

  @override
  Future<void> likePost(String postId, String userId) async {
    try{
      await client.from('likes').upsert({
        'post_id': postId,
        'user_id': userId,
      }, onConflict: 'post_id, user_id');
    }
    on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  @override
  Future<void> unlikePost(String postId, String userId) async {
    try {
      await client
          .from('likes')
          .delete()
          .match({'post_id': postId, 'user_id': userId});
    }on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  @override
  Future<List<UserDataModel>> getUsersLike(String postId) async {
    try {
      final response = await client
          .from('likes')
          .select('user_id, users(*)')
          .eq('post_id', postId);
      final result= (response as List).map((item) {
        final user = item['users'];
        return UserDataModel.fromJson(user);
      }).toList();
      return result;
    }on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
      rethrow;
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
  @override
  Future<bool> isPostLiked(String postId, String userId) async {
    try {
      final response = await client
          .from('likes')
          .select('id')
          .match({'post_id': postId, 'user_id': userId})
          .limit(1);
      return response.isNotEmpty;
    }on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
      rethrow;
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  @override
  Future<void> cancelLikeSubscription(String postId)async{
    await likeRealtimeService.unsubscribe(postId);
  }

  @override
  Future<void> listenToLikesChanges(String postId, LikeChangeCallback onChange) async{
    await likeRealtimeService.subscribeToLikes(postId,onChange);
  }


}