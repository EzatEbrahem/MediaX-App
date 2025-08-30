import 'package:equatable/equatable.dart';

class AccountsEntities extends Equatable{
  final String userId;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String profile;
  final String cover;
  final String bio;

  const AccountsEntities({
    required this.userId,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.profile,
  required this.cover,
  required this.bio,
  });

  @override
  List<Object?> get props => [userId,name,email,password,phone,profile,cover,bio];
}