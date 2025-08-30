import 'dart:io';
import 'package:hive/hive.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Profile/Data/dataSource/follow_real_time_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:mime/mime.dart';
import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../models/follow_request_model.dart';
import '../models/friend_ship_model.dart';

abstract class BaseUserRemoteDataSource {
  Future<void> updateUserData(UpdateUserDataParameters updateUserParameter);
  Future<void> sendFollowRequest(String senderId, String receiverId);
  Future<void> cancelFollowRequest(String requestId);
  Future<void> respondToFollowRequest(String requestId, FollowRequestType status);
  Future<void> unfriend(String user1Id, String user2Id);
  Future<List<FollowRequestModel>> getPendingRequests(String userId);
  Future<List<FriendshipModel>> getFriends(String userId);
  Future<void> loadInitialFollowRequests(String userId, FollowRequestsChangeCallback callback);
  Future<void> loadInitialFriendships(String userId, FriendshipsChangeCallback callback);
  Future<void> unsubscribeFromFollowRequests();
}
class UserRemoteDataSource implements BaseUserRemoteDataSource {
  final FollowRealtimeService followRealtimeService;
  final SupabaseClient client;

  UserRemoteDataSource(this.client, this.followRealtimeService);

  @override
  Future<void> updateUserData(UpdateUserDataParameters updateUserParameter) async {
    try{
    final userId = client.auth.currentUser!.id;
    final updates = <String, dynamic>{};
    if (updateUserParameter.name != null) updates['name'] = updateUserParameter.name;
    if (updateUserParameter.bio != null) updates['bio'] = updateUserParameter.bio;
    if (updateUserParameter.profileImage != null) {
      final profileUrl = await uploadImage(updateUserParameter.profileImage!, 'profiles/$userId');
      updates['profile'] = profileUrl;
    }
    if (updateUserParameter.coverImage != null) {
      final coverUrl = await uploadImage(updateUserParameter.coverImage!, 'covers/$userId');
      updates['cover'] = coverUrl;
    }
    if (updates.isNotEmpty) {
      final response = await client
          .from('users')
          .update(updates)
          .eq('id', userId)
          .select()
          .single();
      final box = Hive.box<UserDataModel>('userBox');
      box.put('user', UserDataModel.fromJson(response));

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
  Future<String> uploadImage(File file, String path) async {
    try {
      final compressedFile = await _compressImage(file);
      final bytes = await compressedFile.readAsBytes();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final response = await client.storage.from('users').uploadBinary(
        '$path/$fileName',
        bytes,
        fileOptions: FileOptions(
          cacheControl: '3600',
          upsert: true,
          contentType: lookupMimeType(fileName),
        ),
      );

      if (response.isEmpty) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'UPLOAD_FAILED',
            statusMessage: 'Could not upload image.',
          ),
        );
      }
      return client.storage.from('users').getPublicUrl('$path/$fileName');
    } on PostgrestException catch (e) {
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
  Future<File> _compressImage(File file) async {
    final targetPath =
        '${file.parent.path}/temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality:  20,
      format: CompressFormat.jpeg,
      minWidth: 900,
      minHeight: 900
    );

    if (result == null) {
      return file;
    } else {
      return File(result.path);
    }
  }

  @override
  Future<void> cancelFollowRequest(String requestId)async {
    try {
      await client.from('follow_requests').delete().eq('id', requestId);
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
  Future<List<FriendshipModel>> getFriends(String userId)  async {
    try {
      final data = await client
          .from('friendships')
          .select('id, user1_id, user2_id, created_at')
          .or('user1_id.eq.$userId,user2_id.eq.$userId')
          .order('created_at', ascending: false);

      return data.map<FriendshipModel>(
              (json) => FriendshipModel.fromJson(json)).toList();
    } on PostgrestException catch (e) {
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
  Future<List<FollowRequestModel>> getPendingRequests(String userId) async {
    try {
      final data = await client
          .from('follow_requests')
          .select('*, users:sender_id(*)')
          .eq('receiver_id', userId)
          .eq('status', FollowRequestType.pending.name)
          .order('created_at', ascending: false);

      return data.map<FollowRequestModel>(
              (json) => FollowRequestModel.fromJson(json)).toList();
    } on PostgrestException catch (e) {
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
  Future<void> respondToFollowRequest(String requestId, FollowRequestType status) async {
    try {
      if (status == FollowRequestType.accepted) {
        final request = await client
            .from('follow_requests')
            .select('sender_id, receiver_id')
            .eq('id', requestId)
            .single();

        await client.from('friendships').insert({
          'user1_id': request['sender_id'],
          'user2_id': request['receiver_id'],
        });

        await client
            .from('follow_requests')
            .delete()
            .eq('id', requestId);
      }

      if (status == FollowRequestType.rejected) {
        await client
            .from('follow_requests')
            .delete()
            .eq('id', requestId);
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

  @override
  Future<void> sendFollowRequest(String senderId, String receiverId)async {
    try {
      await client.from('follow_requests').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'status': FollowRequestType.pending.name,
      });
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
  Future<void> unfriend(String user1Id, String user2Id) async {
    try {
      await client.from('friendships')
          .delete()
          .or('and(user1_id.eq.$user1Id,user2_id.eq.$user2Id),and(user1_id.eq.$user2Id,user2_id.eq.$user1Id)');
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
  Future<void> loadInitialFollowRequests(String userId, FollowRequestsChangeCallback callback)async {
   await followRealtimeService.initFollowRequests(userId, callback);
  }

  @override
  Future<void> loadInitialFriendships(String userId, FriendshipsChangeCallback callback) async {
    await followRealtimeService.initFriendships(userId, callback);
  }


  @override
  Future<void> unsubscribeFromFollowRequests() async {
    await followRealtimeService.unsubscribeAll();

  }


}

