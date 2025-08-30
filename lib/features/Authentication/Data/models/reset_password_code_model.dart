
import '../../Domain/entities/reset_password_code_entities.dart';

class ResetPasswordCodeModel extends ResetPasswordCode {

  const ResetPasswordCodeModel({
    required super.code,
    required super.expiresAt,
  });

  factory ResetPasswordCodeModel.fromJson(Map<String, dynamic> json) {
    return ResetPasswordCodeModel(
      code: json['code'],
      expiresAt: DateTime.parse(json['expiresAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
  factory ResetPasswordCodeModel.fromEntity(ResetPasswordCode resetPasswordCode) =>
      ResetPasswordCodeModel(code: resetPasswordCode.code, expiresAt: resetPasswordCode.expiresAt);

  ResetPasswordCode toEntity() => ResetPasswordCode(code: code, expiresAt: expiresAt);

}
