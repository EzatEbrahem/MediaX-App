import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:social_app/features/Profile/Domain/entities/follow_request_entity.dart';
import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';

import '../../../../core/utils/enums.dart';

class ProfileState extends Equatable {
  final ProfileStates profileStates;
  final ImageCoverStates imageCoverStates;
  final ImageProfileStates imageProfileStates;
  final String imageProfileError;
  final String profileError;
  final String imageCoverError;
 final  File? profileImage;
  final File? coverImage;
  final String profileUrl;
  final String coverUrl;
  final List<FollowRequestEntity> inComingFollowRequests;
  final List<FollowRequestEntity> outComingFollowRequests;
  final List<FriendShipEntity> friendShips;
  final List<FriendShipEntity> myFriendShips;
  final FollowActionState followActionState;
  final FollowActionType? followActionType;
  final String followError;
  final ShowPostsFriendUserTabs selectedTab;

  const ProfileState({
    this.profileUrl='',
    this.coverUrl='',
    this.imageProfileError='',
    this.imageCoverError='',
    this.followError = '',
    this.coverImage,
    this.profileImage,
    this.imageCoverStates=ImageCoverStates.initial,
    this.imageProfileStates=ImageProfileStates.initial,
    this.profileStates = ProfileStates.initial,
    this.profileError='',
    this.outComingFollowRequests=const[],
    this.inComingFollowRequests=const[],
    this.friendShips=const[],
    this.myFriendShips=const[],
    this.followActionState = FollowActionState.initial,
    this.followActionType ,
     this.selectedTab=ShowPostsFriendUserTabs.posts ,
  });

  ProfileState copyWith({
    ProfileStates? profileStates,
    ImageCoverStates? imageCoverStates,
    ImageProfileStates? imageProfileStates,
    String? imageProfileError,
    String? imageCoverError,
    String? profileError,
    Object? profileImage = _sentinel,
    Object? coverImage = _sentinel,
    Object? profileUrl = _sentinel,
    Object? coverUrl = _sentinel,
    List<FollowRequestEntity>? inComingFollowRequests,
    List<FollowRequestEntity>? outComingFollowRequests,
    List<FriendShipEntity>? friendShips,
    List<FriendShipEntity>? myFriendShips,
    FollowActionState? followActionState,
    Object? followActionType = _sentinel,
    String? followError,
    ShowPostsFriendUserTabs? selectedTab,

  }) {
    return ProfileState(
      profileStates: profileStates ?? this.profileStates,
      profileError: profileError ?? this.profileError,

      profileImage: profileImage == _sentinel ? this.profileImage : profileImage as File?,
      coverImage: coverImage == _sentinel ? this.coverImage : coverImage as File?,

      profileUrl: profileUrl == _sentinel ? this.profileUrl : profileUrl as String,
      coverUrl: coverUrl == _sentinel ? this.coverUrl : coverUrl as String,

      imageCoverError: imageCoverError ?? this.imageCoverError,
      imageProfileError: imageProfileError ?? this.imageProfileError,
      imageProfileStates: imageProfileStates ?? this.imageProfileStates,
      imageCoverStates: imageCoverStates ?? this.imageCoverStates,
      inComingFollowRequests: inComingFollowRequests ?? this.inComingFollowRequests,
      outComingFollowRequests: outComingFollowRequests ?? this.outComingFollowRequests,
      friendShips: friendShips ?? this.friendShips,
      myFriendShips: myFriendShips ?? this.myFriendShips,
      followActionState: followActionState ?? this.followActionState,
      followActionType: followActionType == _sentinel ? this.followActionType : followActionType as FollowActionType?,
      followError: followError ?? this.followError,
      selectedTab: selectedTab ?? this.selectedTab,

    );
  }


  @override
  List<Object?> get props => [followActionState,
    followActionType,friendShips,outComingFollowRequests,
    followError,inComingFollowRequests,imageCoverStates,imageCoverError,
    imageProfileStates,imageProfileError,profileStates, profileError,
    coverImage,coverUrl,profileImage,profileUrl,selectedTab,myFriendShips];
}
class _Sentinel {
  const _Sentinel();
}

const _sentinel = _Sentinel();
