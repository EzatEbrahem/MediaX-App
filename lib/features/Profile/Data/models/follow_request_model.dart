import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Profile/Domain/entities/follow_request_entity.dart';
import '../../../Authentication/Data/models/user_model.dart';

class FollowRequestModel extends FollowRequestEntity {

  const FollowRequestModel({
    required super.id,
    required super.senderId,
    required super.receiverId,
    required super.status,
    required super.createdAt,
     super.senderUser});

  factory FollowRequestModel.fromJson(Map<String, dynamic> json) {
    return FollowRequestModel(
      id: json['id'] ?? '',
      senderId: json['sender_id'] ?? '',
      receiverId: json['receiver_id'] ?? '',
      status: FollowRequestType.values.firstWhere(
            (e) => e.name == (json['status'] ?? 'pending'),
        orElse: () => FollowRequestType.pending,
      ),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      senderUser: json['users'] != null ? UserDataModel.fromJson(json['users']) : UserDataModel.empty(),
    );

}
  FollowRequestModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    FollowRequestType? status,
    DateTime? createdAt,
    UserDataModel? senderUser,
  }) {
    return FollowRequestModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      senderUser: senderUser ?? this.senderUser,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FollowRequestModel.fromEntity(FollowRequestEntity followRequest) => FollowRequestModel(
    id: followRequest.id,
    senderId: followRequest.senderId,
    receiverId: followRequest.receiverId,
    status: followRequest.status,
    createdAt:followRequest.createdAt,
    senderUser: followRequest.senderUser != null ? UserDataModel.fromEntity(followRequest.senderUser!) : UserDataModel.empty(),

  );

  FollowRequestEntity toEntity() => FollowRequestEntity(
    id: id,
    senderId: senderId,
    receiverId: receiverId,
    status: status,
    createdAt:createdAt,
    senderUser: senderUser
  );
}
