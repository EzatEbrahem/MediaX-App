import 'package:equatable/equatable.dart';

class ResetPasswordCode extends Equatable {
  final String code;
  final DateTime expiresAt;

  const ResetPasswordCode({
    required this.code,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [code,expiresAt];


}
