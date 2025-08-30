import 'package:equatable/equatable.dart';
import 'package:social_app/core/usecase/base_usecase.dart';

import '../../Domain/repository/base_authentication_repository.dart';

abstract class AuthenticationEvent extends Equatable{
}
class ShowPasswordEvent extends AuthenticationEvent{
  @override
  List<Object?> get props => [];
}
class LogOutEvent extends AuthenticationEvent{
  @override
  List<Object?> get props => [];
}
class ShowConfirmPasswordEvent extends AuthenticationEvent{
  @override
  List<Object?> get props => [];
}
class ShowResetPasswordEvent extends AuthenticationEvent{
  @override
  List<Object?> get props => [];
}
class CountryCodeChangedEvent extends AuthenticationEvent {
  final String selectedCode;
  CountryCodeChangedEvent(this.selectedCode);
  @override
  List<Object?> get props => [selectedCode];
}
class ShowLoginPasswordEvent extends AuthenticationEvent{
  @override
  List<Object?> get props => [];
}
class SignUpEvent extends AuthenticationEvent{
final String name;
final String email;
final String phone;
final String password;

SignUpEvent(this.name, this.email, this.phone, this.password);

  @override

  List<Object?> get props =>[name,email,password,phone];

}
class EmailOTPStarted extends AuthenticationEvent {
  EmailOTPStarted();
  @override
  List<Object?> get props => [];
}
class EmailOTPChanged extends AuthenticationEvent {
  final String code;
  EmailOTPChanged(this.code);
  @override
  List<Object?> get props => [code];
}
class EmailOTPTick extends AuthenticationEvent {
  EmailOTPTick();
  @override
  List<Object?> get props => [];
}
class EmailOTPVerifyPressed extends AuthenticationEvent {
  final String name;
  final String email;
  final String password;
  final String phone;
  final String code;
  EmailOTPVerifyPressed({required this.name, required this.password, required this.phone,  required this.email, required this.code});
  @override
  List<Object?> get props => [name,email,phone,password,code];
}
class EmailOTPResendPressed extends AuthenticationEvent {
  final String email;
  EmailOTPResendPressed(this.email);
  @override
  List<Object?> get props => [email];
}
class SignInWithGoogleEvent extends AuthenticationEvent{
  SignInWithGoogleEvent();
  @override
  List<Object?> get props => [];

}
class SignInWithEmailAndPasswordEvent extends AuthenticationEvent{
  final SignInParameters signInParameters ;
  SignInWithEmailAndPasswordEvent(this.signInParameters);
  @override
  List<Object?> get props => [signInParameters];

}
class GetUserDataEvent extends AuthenticationEvent{
  GetUserDataEvent();
  @override
  List<Object?> get props => [];

}
class ForgetPasswordEvent extends AuthenticationEvent{
  final String email ;
  ForgetPasswordEvent(this.email);
  @override
  List<Object?> get props => [email];

}
class VerifyResetPasswordEvent extends AuthenticationEvent{
  final ResetPasswordVerificationParameters resetPasswordVerificationParameters ;
  VerifyResetPasswordEvent(this.resetPasswordVerificationParameters);
  @override
  List<Object?> get props => [resetPasswordVerificationParameters];

}
class SignInWithFingerprintEvent extends AuthenticationEvent {
  @override
  List<Object?> get props => [];
}
class StoreCredentialsEvent extends AuthenticationEvent {
  final String email;
  final String password;

  StoreCredentialsEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email,password];
}
class GetStoredCredentialsEvent extends AuthenticationEvent {
  GetStoredCredentialsEvent();

  @override
  List<Object?> get props => [];
}
class ClearCredentialsEvent extends AuthenticationEvent {
  @override
  List<Object?> get props => [];
}
class CheckBiometricSupportEvent extends AuthenticationEvent {
  @override
  List<Object?> get props => [];
}
class EnableFingerprintEvent extends AuthenticationEvent {
  final bool enable;
  final String email;
  final String password;

  EnableFingerprintEvent({
    required this.enable,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [enable,email,password];
}
class SetNavigatedEvent extends AuthenticationEvent {
  @override
  List<Object?> get props => [];
}

