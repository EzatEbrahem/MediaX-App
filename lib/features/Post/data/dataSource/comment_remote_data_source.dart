import 'package:hive/hive.dart';
import 'package:social_app/features/Post/data/models/comment_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../domain/repository/base_comment_repository.dart';

abstract class BaseCommentRemoteDataSource {
  Future<CommentModel> addComment(CommentParameters commentParameter);
  Future<void> deleteComment(String commentId);
  Future<List<CommentModel>> getComments(String postId);
}
class CommentRemoteDataSource extends BaseCommentRemoteDataSource{
  final SupabaseClient client;

  CommentRemoteDataSource(this.client);

  @override
  Future<CommentModel> addComment(CommentParameters commentParameter) async {
    try{
      final box = Hive.isBoxOpen('userBox')
          ? Hive.box<UserDataModel>('userBox')
          : await Hive.openBox<UserDataModel>('userBox');
      final UserDataModel user = box.get('user')!;
      final CommentModel commentModel=CommentModel(id: '', postId: commentParameter.postId, userId: user.userId, content: commentParameter.comment, createdAt: DateTime.now(),parentCommentId: commentParameter.commentParentId);
      final response = await client.from('comments').insert(commentModel.toMap()).select('*, users(*)').single();
      return CommentModel.fromJson(response);
    }
    on PostgrestException catch (e) {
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
  Future<void> deleteComment(String commentId) async {
    try{
      await client.from('comments').delete().eq('id', commentId);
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
  Future<List<CommentModel>> getComments(String postId) async {
    try{
      final data = await client
          .from('comments')
          .select('*, users(*)')
          .eq('post_id', postId)
          .order('created_at', ascending: true);
      final List<CommentModel> result= (data as List)
          .map((json) => CommentModel.fromJson(json))
          .toList();

      return  result;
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


}