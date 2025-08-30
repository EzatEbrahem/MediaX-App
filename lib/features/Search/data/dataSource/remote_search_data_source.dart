import 'package:social_app/features/Search/data/models/account_model.dart';
import 'package:social_app/features/Search/data/models/post_search_model.dart';
import 'package:social_app/features/Search/data/models/tag_search_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';


abstract class BaseSearchRemoteDataSource{
 Future<List<AccountModel>> getAccounts(String accountName);
 Future<List<PostSearchModel>> getPosts(String content);
 Future<List<TagSearchModel>> getTags(String tag);
 Future<List<PostSearchModel>> getPostsByTagId(String tagId);
}
class SearchRemoteDataSource extends BaseSearchRemoteDataSource{
  final SupabaseClient client;

   SearchRemoteDataSource(this.client);

  @override
  Future<List<AccountModel>> getAccounts(String accountName) async {
    try {
      final response = await client
          .from('users')
          .select()
          .ilike('name','$accountName%');
      return (response as List<dynamic>)
          .map((json) => AccountModel.fromJson(json))
          .toList();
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
  Future<List<PostSearchModel>> getPosts(String content)async {
    try {
      final response = await client
          .from('posts')
          .select('*, users(*)')
          .ilike('content','%$content%');
      return (response as List<dynamic>)
          .map((json) => PostSearchModel.fromJson(json))
          .toList();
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
  Future<List<TagSearchModel>> getTags(String tag)async {
    try {
      final response = await client
          .from('tags')
          .select('id, name,post_tags(post_id)')
          .ilike('name', '$tag%');
      return (response as List<dynamic>)
          .map((json) => TagSearchModel.fromJson(json))
          .toList();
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
  Future<List<PostSearchModel>> getPostsByTagId(String tagId) async {
    try {
      final response = await client
          .from('post_tags')
          .select('posts(*, users(*))')
          .eq('tag_id', tagId);
      return (response as List).map((e) {
        final postJson = e['posts'];
        return PostSearchModel.fromJson(postJson);
      }).toList();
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