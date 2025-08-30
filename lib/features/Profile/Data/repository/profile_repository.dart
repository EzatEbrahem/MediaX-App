import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Profile/Data/dataSource/follow_real_time_service.dart';
import 'package:social_app/features/Profile/Data/dataSource/profile_remote_data_source.dart';
import 'package:social_app/features/Profile/Domain/entities/follow_request_entity.dart';
import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

import '../../../../core/error/exceptions.dart';

class ProfileRepository extends BaseProfileRepository{
  final BaseUserRemoteDataSource baseUserRemoteDataSource;

  ProfileRepository(this.baseUserRemoteDataSource);

  @override
  Future<Either<Failure, void>> updateUserData(UpdateUserDataParameters updateUserParameter)async {
    try{
      final result= await baseUserRemoteDataSource.updateUserData(updateUserParameter);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> cancelFollowRequest(String requestId) async{
    try{
    final result= await baseUserRemoteDataSource.cancelFollowRequest(requestId);
    return Right(result);
  }on ServerException catch(e){
    return Left(ServerFailure(e.errorMessageModel.statusMessage));
  }
  }

  @override
  Future<Either<Failure, List<FriendShipEntity>>> getFriends(String userId) async{
    try{
      final result= await baseUserRemoteDataSource.getFriends(userId);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<FollowRequestEntity>>> getPendingRequests(String userId) async{
    try{
      final result= await baseUserRemoteDataSource.getPendingRequests(userId);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
  @override
  Future<Either<Failure, void>> respondToFollowRequest(String requestId, FollowRequestType status) async{
    try{
      final result= await baseUserRemoteDataSource.respondToFollowRequest(requestId,  status);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
  @override
  Future<Either<Failure, void>> sendFollowRequest(String senderId, String receiverId) async{
    try{
      final result= await baseUserRemoteDataSource.sendFollowRequest(senderId,  receiverId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
  @override
  Future<Either<Failure, void>> unfriend(String user1Id, String user2Id)async {
    try{
      final result= await baseUserRemoteDataSource.unfriend(user1Id,user2Id);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> loadInitialFollowRequests(String userId, FollowRequestsChangeCallback callback) async{
    try{
      final result=await baseUserRemoteDataSource.loadInitialFollowRequests(userId,callback);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> loadInitialFriendships(String userId, FriendshipsChangeCallback callback)async {
    try{
      final result=await baseUserRemoteDataSource.loadInitialFriendships(userId,callback);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }


  @override
  Future<Either<Failure, void>> unsubscribeFromFollowRequests()async {
    try{
      final result=await baseUserRemoteDataSource.unsubscribeFromFollowRequests();
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

}