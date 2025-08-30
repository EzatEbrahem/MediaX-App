import 'package:hive/hive.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';

part 'account_model.g.dart';
@HiveType(typeId: 1)
class AccountModel extends AccountsEntities {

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

  const AccountModel({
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

  factory AccountModel.fromJson(Map<String, dynamic> json) => AccountModel(
    userId: json['id'],
    name: json['name'],
    email: json['email'],
    password: '',
    phone: json['phone'],
    profile: json['profile'],
    cover: json['cover'],
    bio: json['bio'],
  );

  Map<String, dynamic> toMap() => {
    'id': userId,
    'name': name,
    'email': email,
    'phone': phone,
    'profile': profile,
    'cover': cover,
    'bio': bio,
  };
  factory AccountModel.fromEntity(AccountsEntities user) =>
      AccountModel(userId: user.userId, name: user.name, email: user.email, password: user.password, phone: user.phone, profile: user.profile, cover: user.cover,bio: user.bio);

  AccountsEntities toEntity() => AccountsEntities(userId: userId, name: name, email: email, password: password, phone: phone, profile: profile, cover: cover,bio:bio);
  factory AccountModel.empty() => AccountModel(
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
