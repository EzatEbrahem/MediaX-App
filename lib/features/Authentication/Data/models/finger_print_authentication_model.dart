
import '../../Domain/entities/finger_print_authentication.dart';

class FingerprintAuthModel extends FingerprintAuthEntity {
  const FingerprintAuthModel({required super.email, required super.password});
  factory FingerprintAuthModel.fromJson(Map<String, dynamic> json) {
    return FingerprintAuthModel(
      email: json['email'],
      password:  json['password'],
    );
  }
  Map<String, dynamic> toMap() => {
    'email': email,
    'password': password,
  };
  factory FingerprintAuthModel.fromEntity(FingerprintAuthEntity fingerPrintAuth) =>
    FingerprintAuthModel(email: fingerPrintAuth.email, password: fingerPrintAuth.password);
  FingerprintAuthEntity toEntity() => FingerprintAuthEntity(email: email, password: password);

}