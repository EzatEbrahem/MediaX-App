import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';
import '../models/tag_model.dart';

abstract class BaseTagRemoteDataSource {
  Future<List<TagModel>> getAllTags();
  Future<void> addTagToPost(String postId, List<String> tags);
  Future<List<TagModel>> getTagsByPost(String postId);
}
class TagRemoteDataSource extends BaseTagRemoteDataSource{
  final SupabaseClient client;

  TagRemoteDataSource(this.client);

  @override
  Future<List<TagModel>> getAllTags() async {
    try {
      final data = await client.from('tags').select();
      return (data as List)
          .map((json) => TagModel.fromJson(json))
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
  Future<List<TagModel>> getTagsByPost(String postId) async {
    try {
      final response = await client
          .from('post_tags')
          .select('tags(*)')
          .eq('post_id', postId);

      return (response as List)
          .map((e) => TagModel.fromJson(e['tags']))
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
  Future<void> addTagToPost(String postId, List<String> tags) async {
    try {
      for (final tag in tags) {
        String tagId = '';

        final existing = await client
            .from('tags')
            .select()
            .ilike('name', tag)
            .limit(1)
            .maybeSingle();

        if (existing != null) {
          tagId = existing['id'];
        } else {
          tagId = const Uuid().v4();
          final TagModel tagModel = TagModel(id: tagId, name: tag);
          await client.from('tags').insert(tagModel.toMap());
        }

        final alreadyLinked = await client
            .from('post_tags')
            .select()
            .eq('post_id', postId)
            .eq('tag_id', tagId)
            .maybeSingle();

        if (alreadyLinked == null) {
          await client.from('post_tags').insert({
            'post_id': postId,
            'tag_id': tagId,
          });
        }
      }

    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong while adding tags.',
        ),
      );
    }
  }

}
