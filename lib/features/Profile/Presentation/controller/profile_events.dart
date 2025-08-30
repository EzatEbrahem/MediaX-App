
import 'package:equatable/equatable.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Profile/Domain/entities/follow_request_entity.dart';
import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';

import '../../Data/dataSource/follow_real_time_service.dart';


abstract class ProfileEvent extends Equatable {}

class UpdateUserEvent extends ProfileEvent {
 final UpdateUserDataParameters userDataParameters;

  UpdateUserEvent( this.userDataParameters);

  @override
  List<Object?> get props =>[userDataParameters];
}
class PickProfileImageEvent extends ProfileEvent {

 @override
 List<Object?> get props => [];
}
class PickCoverImageEvent extends ProfileEvent {

 @override
 List<Object?> get props => [];
}
class ClearEditProfileEvent extends ProfileEvent {

 @override
 List<Object?> get props => [];
}
class SendFollowRequestEvent extends ProfileEvent {
 final UserData sender;
 final UserData receiver;
 SendFollowRequestEvent({required this.sender, required this.receiver});

  @override
 List<Object?> get props => [sender,receiver];
}
class CancelFollowRequestEvent extends ProfileEvent {
 final String requestId;

 CancelFollowRequestEvent(this.requestId,);

 @override
 List<Object?> get props => [requestId];
}
class RespondToFollowRequestEvent extends ProfileEvent {
 final UserData userResponded;
 final String requestId;
 final FollowRequestType status;
 RespondToFollowRequestEvent(this.requestId,this.status,this.userResponded);

 @override
 List<Object?> get props => [requestId,status,userResponded];
}
class UnfriendEvent extends ProfileEvent {
 final String user1Id;
 final String user2Id;
 UnfriendEvent(this.user1Id,this.user2Id);

 @override
 List<Object?> get props => [user1Id,user2Id];
}
class GetPendingRequestsEvent extends ProfileEvent {
 final String userId;
 GetPendingRequestsEvent(this.userId);

 @override
 List<Object?> get props => [userId];
}
class GetFriendsEvent extends ProfileEvent {
 final String userId;
 GetFriendsEvent(this.userId);

 @override
 List<Object?> get props => [userId];
}

class InitRealtimeEvent extends ProfileEvent {
 final String currentUserId;
 final String profileUserId;
 InitRealtimeEvent({required this.profileUserId, required this.currentUserId});
 @override List<Object?> get props => [profileUserId,currentUserId];
}

class FollowRequestsChangedEvent extends ProfileEvent {
 final List<FollowRequestEntity> requests;
 final FollowRequestRealtimeAction action;
 final FollowRequestSource source;
  FollowRequestsChangedEvent(this.requests, this.action, this.source);
 @override List<Object?> get props => [requests, action, source];
}

class FriendshipsChangedEvent extends ProfileEvent {
 final List<FriendShipEntity> friends;
 final FriendshipRealtimeAction action;
 final bool isMine;
  FriendshipsChangedEvent(this.friends, this.action,{this.isMine = false});
 @override List<Object?> get props => [friends, action,isMine];
}
class UnsubscribeAll extends ProfileEvent{
 @override List<Object?> get props => [];
}
class ChangeSelectedTabsEvent extends ProfileEvent{
 final ShowPostsFriendUserTabs showPostsFriendUserTabs;
 ChangeSelectedTabsEvent(this.showPostsFriendUserTabs);
 @override List<Object?> get props => [showPostsFriendUserTabs];
}


