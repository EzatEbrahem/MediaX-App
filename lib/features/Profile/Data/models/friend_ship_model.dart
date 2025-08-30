import 'package:social_app/features/Profile/Domain/entities/friend_ship_entity.dart';

import '../../../Authentication/Data/models/user_model.dart';

class FriendshipModel extends FriendShipEntity {
  const FriendshipModel(
      {required super.id,
        required super.user1Id,
        required super.user2Id,
        super.user1,
        super.user2,
        required super.createdAt});

  factory FriendshipModel.fromJson(Map<String, dynamic> json) {
    return FriendshipModel(
      id: json['id']?.toString() ?? '',
      user1Id: json['user1_id']?.toString() ?? '',
      user2Id: json['user2_id']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      user1: json['user1'] != null
          ? UserDataModel.fromJson(json['user1'])
          : UserDataModel.empty(),
      user2: json['user2'] != null
          ? UserDataModel.fromJson(json['user2'])
          : UserDataModel.empty(),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'user1_id': user1Id,
      'user2_id': user2Id,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FriendshipModel.fromEntity(FriendShipEntity friendShip) => FriendshipModel(
    id: friendShip.id,
    user1Id: friendShip.user1Id,
    user2Id: friendShip.user2Id,
    createdAt: friendShip.createdAt,
  );

  FriendShipEntity toEntity() => FriendShipEntity(
    id: id,
    user1Id: user1Id,
    user2Id: user2Id,
    createdAt: createdAt,
  );
}
