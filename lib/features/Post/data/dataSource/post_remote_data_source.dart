import 'dart:io';
import 'package:hive/hive.dart';
import 'package:social_app/features/Post/data/dataSource/tag_remote_data_source.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';
import '../../../Authentication/Data/models/user_model.dart';
import 'post_real_time_service.dart';
import '../models/post_model.dart';

abstract class BasePostRemoteDataSource {
  Future<void> addPost(String content,File? postImage);
  Future<void> editePost(String content,String postId);
  Future<void> deletePost(String postId);
  Future<List<PostModel>> getPostsByUser(String userId);
  Future<List<PostModel>> getPostsTagId(String tagId);
  Future<String> getTagIdByName(String tag);
  Future<void> listenToPostsChanges(Function(PostModel, PostRealtimeAction) onChange);
  Future<void> cancelPostSubscription();
}
class PostRemoteDataSource extends BasePostRemoteDataSource{
  final SupabaseClient client;
  final PostRealtimeService postRealtimeService;
  final BaseTagRemoteDataSource baseTagRemoteDataSource;

  PostRemoteDataSource(this.client, this.postRealtimeService, this.baseTagRemoteDataSource);
  @override
  Future<void> addPost(String content, File? postImage) async {
    try {
      final box = Hive.isBoxOpen('userBox')
          ? Hive.box<UserDataModel>('userBox')
          : await Hive.openBox<UserDataModel>('userBox');
      final UserDataModel user = box.get('user')!;
      final createdAt = DateTime.now();
        final postId = const Uuid().v4();
      String imageUrl = '';
      if (postImage != null) {
        final imageBytes = await postImage.readAsBytes();
        final uploadRes = await client.storage
            .from('users')
            .uploadBinary('posts/${user.userId}/$postId.jpg', imageBytes,
            fileOptions: FileOptions(cacheControl: '3600', upsert: true));
        if (uploadRes.isEmpty) {
          throw ServerException(
            errorMessageModel: ErrorMessageModel(
              statusCode: 'UPLOAD_FAILED',
              statusMessage: 'Could not upload image.',
            ),
          );
        }
        imageUrl = client.storage
            .from('users')
            .getPublicUrl('posts/${user.userId}/$postId.jpg');
      }
      final postModel= PostModel(id: postId, userId: user.userId, createdAt: createdAt,imageUrl:imageUrl ,content: content);
      await client.from('posts').insert(postModel.toMap());
      final RegExp tagExp = RegExp(r'#([\p{L}0-9_]+)', unicode: true);
      final matches = tagExp.allMatches(content);
      final tags = matches.map((m) => m.group(0)!).toSet().toList();
      if (tags.isNotEmpty) {
        await baseTagRemoteDataSource.addTagToPost(postId, tags);
      }
      imageUrl='';
    } on PostgrestException catch (e) {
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
  Future<void> deletePost(String postId)  async {
    try {
      await client.from('posts').delete().eq('id', postId);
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
  Future<List<PostModel>> getPostsByUser(String userId) async {
    try {
      final data = await client
          .from('posts')
          .select('*, users(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (data as List)
          .map((json) => PostModel.fromJson(json))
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
  Future<void> cancelPostSubscription() async{
    postRealtimeService.unsubscribe();
  }

  @override
  Future<void> listenToPostsChanges(Function(PostModel p1, PostRealtimeAction p2) onChange) async{
    postRealtimeService.subscribeToPosts(onChange);
  }

  @override
  Future<List<PostModel>> getPostsTagId(String tagId)async {
    try {
      final response = await client
          .from('post_tags')
          .select('posts(*, users(*))')
          .eq('tag_id', tagId);
      return (response as List).map((e) {
        final postJson = e['posts'];
        return PostModel.fromJson(postJson);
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

  @override
  Future<String> getTagIdByName(String tag)async {
    try {
    final response = await client
        .from('tags')
        .select('id')
        .eq('name', tag).maybeSingle();
      return response?['id'] as String;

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
  Future<void> editePost(String content, String postId)async {
    try {
      await client.from('posts').update({'content': content}).eq('id', postId);
      final RegExp tagExp = RegExp(r'#([\p{L}0-9_]+)', unicode: true);
      final matches = tagExp.allMatches(content);
      final tags = matches.map((m) => m.group(0)!).toSet().toList();
      if (tags.isNotEmpty) {
        await baseTagRemoteDataSource.addTagToPost(postId, tags);
      }
    } on PostgrestException catch (e) {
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

}