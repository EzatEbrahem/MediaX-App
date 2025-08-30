import 'package:hive/hive.dart';
import '../../Domain/entities/user_entities.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserDataModel extends UserData {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String password;

  @HiveField(4)
  final String phone;

  @HiveField(5)
  final String profile;

  @HiveField(6)
  final String cover;

  @HiveField(7)
  final String bio;

  const UserDataModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.profile,
    required this.cover,
    required this.bio,
  }) : super(
    userId: userId,
    name: name,
    email: email,
    password: password,
    phone: phone,
    profile: profile,
    cover: cover,
    bio: bio,
  );

  factory UserDataModel.fromJson(Map<String, dynamic> json) => UserDataModel(
    userId: json['id'],
    name: json['name'],
    email: json['email'],
    password: '',
    phone: json['phone'],
    profile: json['profile'],
    cover: json['cover'],
    bio: json['bio'],
  );

  Map<String, dynamic> toMap(String? provider) => {
    'id': userId,
    'name': name,
    'email': email,
    'phone': phone,
    'profile': profile,
    'cover': cover,
    'bio': bio,
    'provider':provider
  };
  factory UserDataModel.fromEntity(UserData user) =>
      UserDataModel(userId: user.userId, name: user.name, email: user.email, password: user.password, phone: user.phone, profile: user.profile, cover: user.cover,bio: user.bio);

  UserData toEntity() => UserData(userId: userId, name: name, email: email, password: password, phone: phone, profile: profile, cover: cover,bio:bio);
  factory UserDataModel.empty() => UserDataModel(
    userId: '',
    name: '',
    email: '',
    phone: '',
    profile: '',
    cover: '',
    password: '',
    bio: '',
  );
}
