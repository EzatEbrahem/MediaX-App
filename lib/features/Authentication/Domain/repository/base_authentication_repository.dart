import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import '../../../../core/error/failure.dart';
import '../entities/finger_print_authentication.dart';
import '../entities/reset_password_code_entities.dart';
import '../entities/user_entities.dart';


abstract class BaseAuthenticationRepository{
  Future<Either<Failure,void>> signUpAuthentication(UserData user);
  Future<Either<Failure,UserData>> emailAndPasswordSignInAuthentication(SignInParameters parameters);
  Future<Either<Failure,UserData>> googleSignInAuthentication();
  Future<Either<Failure,void>> verifyResetPasswordAuthentication(ResetPasswordVerificationParameters parameters);
  Future<Either<Failure,ResetPasswordCode>> forgetPasswordAuthentication(String email);
  Future<Either<Failure,UserData>> getUserData();
  Future<Either<Failure,void>> emailVerifyAuthentication(UserDataParameters user,EmailVerificationParameters param);
  Future<Either<Failure,void>> resendOtpEmailAuthentication(String email);
  Future<Either<Failure, void>> storeCredentials(FingerprintAuthEntity entity);
  Future<Either<Failure, FingerprintAuthEntity>> getStoredCredentials();
  Future<Either<Failure, void>> clearCredentials();
  Future<Either<Failure, bool>> authenticateWithBiometrics();
  Future<Either<Failure, bool>> isBiometricSupported();
  Future<Either<Failure, void>> logOut();

}
class SignInParameters extends Equatable{
  final String email;
  final String password;

  const SignInParameters(this.email, this.password);

  @override
  List<Object?> get props => [email,password];


}