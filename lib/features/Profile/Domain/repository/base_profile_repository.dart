import 'package:dartz/dartz.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/entities/follow_request_entity.dart';
import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/enums.dart';
import '../../Data/dataSource/follow_real_time_service.dart';


abstract class BaseProfileRepository {
  Future<Either<Failure,void>> updateUserData(UpdateUserDataParameters updateUserParameter);
  Future<Either<Failure,void>> sendFollowRequest(String senderId, String receiverId);
  Future<Either<Failure,void>> cancelFollowRequest(String requestId);
  Future<Either<Failure,void>>respondToFollowRequest(String requestId, FollowRequestType status);
  Future<Either<Failure,void>> unfriend(String user1Id, String user2Id);
  Future<Either<Failure,List<FollowRequestEntity>>> getPendingRequests(String userId);
  Future<Either<Failure,List<FriendShipEntity>>> getFriends(String userId);
  Future<Either<Failure,void>> loadInitialFollowRequests(String userId, FollowRequestsChangeCallback callback);
  Future<Either<Failure,void>> loadInitialFriendships(String userId, FriendshipsChangeCallback callback);
  Future<Either<Failure,void>> unsubscribeFromFollowRequests();
}
