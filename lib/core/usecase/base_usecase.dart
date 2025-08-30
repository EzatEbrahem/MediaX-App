
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failure.dart';

abstract class BaseUseCase<T, Param1,Param2> {
  Future<Either<Failure, T>> call(Param1 parameters1,Param2 parameters2);
}

class NoParameters extends Equatable {
  const NoParameters();

  @override
  List<Object?> get props => [];
}
class EmailVerificationParameters extends Equatable {
  final String email;
  final String code;
  const EmailVerificationParameters(this.email,this.code);

  @override
  List<Object?> get props => [email,code];
}
class ResetPasswordVerificationParameters extends Equatable {
  final String email;
  final String password;
  final String code;
  const ResetPasswordVerificationParameters({required this.email,required this.password, required this.code});

  @override
  List<Object?> get props => [email,password,code];
}

class UpdateUserDataParameters extends Equatable{
  final String? name;
  final String? bio;
  final File? profileImage;
  final File? coverImage;

  const UpdateUserDataParameters({this.name, this.bio, this.profileImage,
    this.coverImage});

  @override
  List<Object?> get props => [name,bio,profileImage,coverImage];
}
class UserDataParameters extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String profile;
  final String cover;
  const UserDataParameters(this.email, this.id, this.name, this.phone, this.password, this.profile, this.cover);

  @override
  List<Object?> get props => [id,name,email,password,phone,profile,cover];
}

