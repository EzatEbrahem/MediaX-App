import 'package:equatable/equatable.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';

class FriendShipEntity extends Equatable{
  final String id;
  final String user1Id;
  final String user2Id;
  final DateTime createdAt;
  final UserData? user1;
  final UserData? user2;

  const FriendShipEntity({this.user1, this.user2,
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.createdAt});

  @override
  List<Object?> get props =>[id,user1Id,user2Id,createdAt,user1,user2];

}