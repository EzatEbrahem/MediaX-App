import 'package:equatable/equatable.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';

import '../../../../core/utils/enums.dart';

class FollowRequestEntity extends Equatable{
  final String id;
  final String senderId;
  final String receiverId;
  final FollowRequestType status;
  final DateTime createdAt;
  final UserData? senderUser;

  const FollowRequestEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
     this.senderUser,
  });

  @override
  List<Object?> get props =>[id,senderId,receiverId,status,createdAt,senderUser];

}