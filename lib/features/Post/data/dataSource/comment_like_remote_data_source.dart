import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';
import '../../../Authentication/Data/models/user_model.dart';
import 'comment_like_realtime_datasource.dart';

abstract class BaseCommentLikeRemoteDataSource {
  Future<void> likeComment(String commentId, String userId);
  Future<void> unlikeComment(String commentId, String userId);
  Future<List<UserDataModel>> getCommentLikes(String commentId);
  Future<bool> isUserLikedComment(String commentId, String userId);
  Future<void> listenToCommentLikesChanges(String commentId, CommentLikeChangeCallback onChange);
  Future<void> cancelCommentLikeSubscription(String commentId);
}
class CommentLikeRemoteDataSource extends BaseCommentLikeRemoteDataSource{
  final SupabaseClient client;
  final CommentLikeRealtimeService commentLikeRealtimeService;

  CommentLikeRemoteDataSource(this.client, this.commentLikeRealtimeService);

  @override
  Future<void> likeComment(String commentId, String userId) async {
    try{
      await client.from('comment_likes').insert({
      'comment_id': commentId,
      'user_id': userId,
      });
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
  Future<void> unlikeComment(String commentId, String userId) async {
    try {
      await client
          .from('comment_likes')
          .delete()
          .match({'comment_id': commentId, 'user_id': userId});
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
  Future<List<UserDataModel>> getCommentLikes(String commentId) async {
    try{
    final response = await client
        .from('comment_likes')
        .select('user_id, users(*)')
        .eq('comment_id', commentId);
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
  Future<bool> isUserLikedComment(String commentId, String userId)async {
    try{
      final response = await client
          .from('comment_likes')
          .select()
          .eq('comment_id', commentId)
          .eq('user_id', userId);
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
  Future<void> cancelCommentLikeSubscription(String commentId) async{
    await commentLikeRealtimeService.unsubscribe(commentId);

  }

  @override
  Future<void> listenToCommentLikesChanges(String commentId, CommentLikeChangeCallback onChange) async{
    await commentLikeRealtimeService.subscribeToCommentLikes(commentId,onChange);
  }


}
