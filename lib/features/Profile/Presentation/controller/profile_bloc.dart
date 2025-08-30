import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';
import 'package:social_app/features/Profile/Domain/useCases/cancel_follow_request_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/get_friends_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/get_pending_requests_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/load_initial_follow_requests_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/load_initial_friend_ships_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/respond_to_follow_request_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/send_follow_request_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/un_subscribe_from_all_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/unfriend_use_case.dart';
import 'package:social_app/features/Profile/Domain/useCases/update_profile_use_case.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_events.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_states.dart';
import 'package:social_app/features/notifications/Domain/usecases/send_notification_use_case.dart';

import '../../../../core/usecase/base_usecase.dart';
import '../../../../core/utils/enums.dart';
import '../../../notifications/Domain/entities/notification_entity.dart';
import '../../Data/dataSource/follow_real_time_service.dart';
import '../../Domain/entities/follow_request_entity.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UpdateProfileUseCase updateProfileUseCase;
  final SendFollowRequestUseCase sendFollowRequestUseCase;
  final CancelFollowRequestUseCase cancelFollowRequestUseCase;
  final UnFriendUseCase unFriendUseCase;
  final RespondToFollowRequestUseCase respondToFollowRequestUseCase;
  final GetPendingRequestsUseCase getPendingRequestsUseCase;
  final GetFriendsUseCase getFriendsUseCase;
  final LoadInitialFollowRequestsUseCase loadInitialFollowRequestsUseCase;
  final LoadInitialFriendShipsUseCase loadInitialFriendShipsUseCase;
  final UnSubscribeFromAllUseCase unSubscribeFromAllUseCase;
  final SendNotificationUseCase sendNotificationUseCase;
  ProfileBloc(this.updateProfileUseCase, this.sendFollowRequestUseCase,
      this.cancelFollowRequestUseCase, this.unFriendUseCase,
      this.respondToFollowRequestUseCase, this.getPendingRequestsUseCase,
      this.getFriendsUseCase, this.loadInitialFollowRequestsUseCase,
      this.loadInitialFriendShipsUseCase, this.unSubscribeFromAllUseCase,
      this.sendNotificationUseCase)
      : super(const ProfileState()) {

    on<UpdateUserEvent>((event, emit) async {
      emit(state.copyWith(profileStates: ProfileStates.loading));
        final result = await updateProfileUseCase(event.userDataParameters,NoParameters());
        result.fold(
              (l) => emit(state.copyWith(
                profileStates: ProfileStates.error,
            profileError: l.message,
          )),
              (r) => emit(state.copyWith(
                profileStates:ProfileStates.loaded,
            profileError: '',
          )),
        );
    });
    on<PickProfileImageEvent>((event, emit) async {
      emit(state.copyWith(imageProfileStates: ImageProfileStates.loading, profileImage: null));
      final ImagePicker picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        emit(state.copyWith(
          imageProfileStates: ImageProfileStates.selected,
          profileImage: File(pickedFile.path),
        ));
      } else {
        emit(state.copyWith(imageProfileStates: ImageProfileStates.error, profileImage: null));
      }
    });
    on<PickCoverImageEvent>((event, emit) async {
      emit(state.copyWith(imageCoverStates: ImageCoverStates.loading, coverImage: null));
      final ImagePicker picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        emit(state.copyWith(
          imageCoverStates: ImageCoverStates.selected,
          coverImage: File(pickedFile.path),
        ));
      } else {
        emit(state.copyWith(imageCoverStates: ImageCoverStates.error, coverImage: null));
      }
    });
    on<ClearEditProfileEvent>((event, emit) async {
      emit(state.copyWith(
        profileStates: ProfileStates.clear,
          coverImage:null,
          profileImage: null));

    });
    on<SendFollowRequestEvent>((event, emit) async {
      emit(state.copyWith(
        followActionState: FollowActionState.loading,
        followActionType: FollowActionType.sendRequest,
        followError: '',
      ));

      final result = await sendFollowRequestUseCase(
          event.sender.userId, event.receiver.userId);
      result.fold(
            (l) =>
            emit(state.copyWith(
              followActionState: FollowActionState.error,
              followError: l.message,
            )),
            (r)async {
            emit(state.copyWith(
              followActionState: FollowActionState.success,
              followError: '',
            ));
            await sendNotificationUseCase(
            NotificationEntity(
              senderId: event.sender.userId,
              receiverId: event.receiver.userId,
              type: NotificationType.followRequest,
              postId: null,
              senderUser: event.sender,
              commentId: null,
              createdAt: DateTime.now(),
              id: '',
              isRead: false,
            ),NoParameters()
            );
            },
      );
    });
    on<CancelFollowRequestEvent>((event, emit) async {
      emit(state.copyWith(
        followActionState: FollowActionState.loading,
        followActionType: FollowActionType.cancelRequest,
        followError: '',
      ));

      final result = await cancelFollowRequestUseCase(
          event.requestId, NoParameters());
      result.fold(
            (l) =>
            emit(state.copyWith(
              followActionState: FollowActionState.error,
              followError: l.message,
            )),
            (r) =>
            emit(state.copyWith(
              followActionState: FollowActionState.success,
              followError: '',
            )),
      );
    });
    on<RespondToFollowRequestEvent>((event, emit) async {
      final actionType = event.status == FollowRequestType.accepted
          ? FollowActionType.acceptRequest
          : FollowActionType.rejectRequest;

      emit(state.copyWith(
        followActionState: FollowActionState.loading,
        followActionType: actionType,
        followError: '',
      ));

      final result = await respondToFollowRequestUseCase(
          event.requestId, event.status);
      result.fold(
            (l) =>
            emit(state.copyWith(
              followActionState: FollowActionState.error,
              followError: l.message,
            )),
            (r)async {
            emit(state.copyWith(
              followActionState: FollowActionState.success,
              followError: '',
            ));
            if(event.status==FollowRequestType.accepted){
              final request = state.inComingFollowRequests.firstWhereOrNull((req) => req.id == event.requestId);

              await sendNotificationUseCase(
              NotificationEntity(
                senderId: request!.receiverId,
                receiverId:  request.senderId,
                type: NotificationType.followAccepted,
                postId: null,
                commentId: null,
                createdAt: DateTime.now(),
                id: '',
                isRead: false,
              ),NoParameters()
              );
            }
            },
      );
    });
    on<UnfriendEvent>((event, emit) async {
      emit(state.copyWith(
        followActionState: FollowActionState.loading,
        followActionType: FollowActionType.unfriend,
        followError: '',
      ));

      final result = await unFriendUseCase(event.user1Id, event.user2Id);
      result.fold(
            (l) =>
            emit(state.copyWith(
              followActionState: FollowActionState.error,
              followError: l.message,
            )),
            (r) =>
            emit(state.copyWith(
              followActionState: FollowActionState.success,
              followError: '',
            )),
      );
    });
    on<GetPendingRequestsEvent>((event, emit) async {
      emit(state.copyWith(
        followActionType: FollowActionType.initial,
        followActionState: FollowActionState.loading,
        followError: '',
      ));

      final result = await getPendingRequestsUseCase(
          event.userId, NoParameters());
      result.fold(
            (l) =>
            emit(state.copyWith(
              followActionState: FollowActionState.error,
              followError: l.message,
            )),
            (r) =>
            emit(state.copyWith(
              followActionState: FollowActionState.success,
              inComingFollowRequests: r,
              followError: '',
            )),
      );
    });
    on<GetFriendsEvent>((event, emit) async {
      emit(state.copyWith(
        followActionState: FollowActionState.loading,
        followError: '',
      ));

      final result = await getFriendsUseCase(event.userId, NoParameters());
      result.fold(
            (l) =>
            emit(state.copyWith(
              followActionState: FollowActionState.error,
              followError: l.message,
            )),
            (r) =>
            emit(state.copyWith(
              followActionState: FollowActionState.success,
              friendShips: r,
              followError: '',
            )),
      );
    });
    on<InitRealtimeEvent>((event, emit) async {
      await loadInitialFollowRequestsUseCase(event.currentUserId, ({
        required requests,
        required action,
        required source,
      }) {
        add(FollowRequestsChangedEvent(requests, action, source));
            });
      await loadInitialFriendShipsUseCase(event.profileUserId, ({
        required friendships,
        required action,
      }) {
        add(FriendshipsChangedEvent(friendships, action, isMine:  false));
      });

      await loadInitialFriendShipsUseCase(event.currentUserId, ({
        required friendships,
        required action,
      }) {
        add(FriendshipsChangedEvent(friendships, action,  isMine: true));
      });
    });
    on<FollowRequestsChangedEvent>((event, emit) async{
      List<FollowRequestEntity> updatedIncoming = List.of(state.inComingFollowRequests);
    List<FollowRequestEntity> updatedOutgoing = List.of(state.outComingFollowRequests);

    List<FollowRequestEntity> targetList(FollowRequestSource src) =>
        src == FollowRequestSource.incoming ? updatedIncoming : updatedOutgoing;

    switch (event.action) {
      case FollowRequestRealtimeAction.initial:
        if (event.source == FollowRequestSource.incoming) {
          updatedIncoming = event.requests;
        } else {
          updatedOutgoing = event.requests;
        }
        break;

      case FollowRequestRealtimeAction.inserted:
        targetList(event.source).insertAll(0, event.requests);
        break;

      case FollowRequestRealtimeAction.updated:
        for (var r in event.requests) {
          final list = targetList(event.source);
          final i = list.indexWhere((x) => x.id == r.id);
          if (i != -1) {
            list[i] = r;
          } else {
            final other = event.source == FollowRequestSource.incoming ? updatedOutgoing : updatedIncoming;
            final j = other.indexWhere((x) => x.id == r.id);
            if (j != -1) other[j] = r;
          }
        }
        break;

      case FollowRequestRealtimeAction.deleted:
        targetList(event.source).removeWhere((x) => event.requests.any((r) => r.id == x.id));
        break;
    }

    emit(state.copyWith(
      inComingFollowRequests: List.of(updatedIncoming ),
      outComingFollowRequests: List.of(updatedOutgoing ),
    ));
    });

    on<FriendshipsChangedEvent>((event, emit) async {
      if (event.isMine) {
        List<FriendShipEntity> updated = List.of(state.myFriendShips);
        switch (event.action) {
          case FriendshipRealtimeAction.initial:
            updated = event.friends;
            break;
          case FriendshipRealtimeAction.inserted:
            updated.insertAll(0, event.friends);
            break;
          case FriendshipRealtimeAction.deleted:
            updated.removeWhere((f) =>
                event.friends.any((del) =>
                del.id == f.id ||
                    (del.user1Id == f.user1Id && del.user2Id == f.user2Id) ||
                    (del.user1Id == f.user2Id && del.user2Id == f.user1Id)
                ),
            );
            break;
        }
        emit(state.copyWith(myFriendShips: updated));
      } else {
        List<FriendShipEntity> updated = List.of(state.friendShips);

        switch (event.action) {
          case FriendshipRealtimeAction.initial:
            updated = event.friends;
            break;
          case FriendshipRealtimeAction.inserted:
            updated.insertAll(0, event.friends);
            break;
          case FriendshipRealtimeAction.deleted:
            updated.removeWhere((f) =>
                event.friends.any((del) =>
                del.id == f.id ||
                    (del.user1Id == f.user1Id && del.user2Id == f.user2Id) ||
                    (del.user1Id == f.user2Id && del.user2Id == f.user1Id)
                ),
            );
            break;
        }
        emit(state.copyWith(friendShips: updated));
      }
    });
    on<UnsubscribeAll>((event, emit) async {
      await unSubscribeFromAllUseCase(NoParameters(), NoParameters());
    });
    on<ChangeSelectedTabsEvent>((event,emit){
     emit(state.copyWith(selectedTab: event.showPostsFriendUserTabs));
    });


  }
}
