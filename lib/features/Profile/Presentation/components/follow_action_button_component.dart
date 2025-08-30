import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_events.dart';

import '../../../../core/utils/enums.dart';
import '../controller/profile_bloc.dart';
import '../controller/profile_states.dart';


class FollowActionButton extends StatelessWidget {
  final UserData currentUser;
  final UserData friendUser;
  final double width;

  const FollowActionButton({
    super.key,
    required this.currentUser,
    required this.friendUser,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final bloc = context.read<ProfileBloc>();

        final isFriend = state.myFriendShips.any(
              (f) =>
          (f.user1Id == currentUser.userId &&
              f.user2Id == friendUser.userId) ||
              (f.user2Id == currentUser.userId &&
                  f.user1Id == friendUser.userId),
        );
        final sentRequest = state.outComingFollowRequests.firstWhereOrNull(
              (r) =>
          r.senderId == currentUser.userId &&
              r.receiverId == friendUser.userId &&
              r.status == FollowRequestType.pending,
        );
        final receivedRequest = state.inComingFollowRequests.firstWhereOrNull(
              (r) =>
          r.senderId == friendUser.userId &&
              r.receiverId == currentUser.userId &&
              r.status == FollowRequestType.pending,
        );

        if (isFriend) {
          final friendship = state.myFriendShips.firstWhere(
                (f) =>
            (f.user1Id == currentUser.userId &&
                f.user2Id == friendUser.userId) ||
                (f.user2Id == currentUser.userId &&
                    f.user1Id == friendUser.userId),
          );

          return _buildButton(
            label: 'Unfriend',
            color: Colors.red[900]!,
            onPressed: () {
              bloc.add(UnfriendEvent(friendship.user1Id, friendship.user2Id));
            },
            width: width,
          );
        }

        if (sentRequest != null) {
          return _buildButton(
            label: 'Cancel Request',
            color: Colors.grey[800]!,
            onPressed: () {
              bloc.add(CancelFollowRequestEvent(sentRequest.id));
            },
            width: width,
          );
        }

        if (receivedRequest != null) {
          return Row(
            children: [
              Expanded(
                child: _buildButton(
                  label: 'Accept',
                  color: Theme.of(context).primaryColor,
                  onPressed: () {
                    bloc.add(
                      RespondToFollowRequestEvent(
                        receivedRequest.id,
                        FollowRequestType.accepted,
                        currentUser,
                      ),
                    );
                  },
                  width: width,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildButton(
                  label: 'Reject',
                  color: Colors.red[900]!,
                  onPressed: () {
                    bloc.add(
                      RespondToFollowRequestEvent(
                        receivedRequest.id,
                        FollowRequestType.rejected,
                        currentUser,
                      ),
                    );
                  },
                  width: width,
                ),
              ),
            ],
          );
        }
        return _buildButton(
          label: 'Follow',
          color: Theme.of(context).primaryColor,
          onPressed: () {
            bloc.add(
              SendFollowRequestEvent(
                sender:  currentUser,
                receiver:  friendUser,
              ),
            );

          },
          width: width,
        );
      },
    );
  }

  Widget _buildButton({
    required String label,
    required Color color,
    required VoidCallback onPressed,
    required double width,
  }) {
    return OutlinedButton(
      style: ButtonStyle(
        side: WidgetStateBorderSide.resolveWith(
              (states) => BorderSide(color: Colors.transparent, width: width * 0.004),
        ),
        backgroundColor:
        WidgetStateColor.resolveWith((states) => color),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: width * 0.037,
        ),
      ),
    );
  }
}
