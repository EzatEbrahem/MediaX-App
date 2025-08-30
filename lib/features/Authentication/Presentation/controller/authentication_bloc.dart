import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Authentication/Domain/useCase/get_user_data_use_case.dart';
import 'package:social_app/features/Authentication/Domain/useCase/log_out_use_case.dart';
import '../../../../core/network/cache_helpher.dart';
import '../../../../core/utils/enums.dart';
import '../../Domain/entities/finger_print_authentication.dart';
import '../../Domain/entities/user_entities.dart';
import '../../Domain/repository/base_authentication_repository.dart';
import '../../Domain/useCase/authenticate_with_biometrics_use_case.dart';
import '../../Domain/useCase/clear_credentials_use_case.dart';
import '../../Domain/useCase/email_password_sign_in_use_case.dart';
import '../../Domain/useCase/email_verify_use_case.dart';
import '../../Domain/useCase/forget_password_use_case.dart';
import '../../Domain/useCase/get_stored_credentials_use_case.dart';
import '../../Domain/useCase/google_sign_in_use_case.dart';
import '../../Domain/useCase/is_biometric_supported_use_case.dart';
import '../../Domain/useCase/resend_otp_email_use_case.dart';
import '../../Domain/useCase/sign_up_use_case.dart';
import '../../Domain/useCase/store_credentials_use_case.dart';
import '../../Domain/useCase/verify_reset_password_use_case.dart';
import 'authentication_event.dart';
import 'authentication_state.dart';

class AuthenticationBloc extends Bloc<AuthenticationEvent, AuthenticationState> {
  Timer? _timer;
  final SignUpUseCase signUpUseCase;
  final EmailAndPasswordSignInUseCase emailAndPasswordSignInUseCase;
  final EmailVerifyUseCase emailVerifyUseCase;
  final ResendOtpEmailUseCase resendOtpEmailUseCase;
  final GoogleSignInUseCase googleSignInUseCase;
  final ForgetPasswordUseCase forgetPasswordUseCase;
  final VerifyResetPasswordUseCase verifyResetPasswordUseCase;
  final StoreCredentialsUseCase storeCredentialsUseCase;
  final GetStoredCredentialsUseCase getStoredCredentialsUseCase;
  final AuthenticateWithBiometricsUseCase authenticateWithBiometricsUseCase;
  final IsBiometricSupportedUseCase isBiometricSupportedUseCase;
  final ClearCredentialsUseCase clearCredentialsUseCase;
  final GetUserDataUseCase getUserDataUseCase;
  final LogOutUseCase logOutUseCase;

  AuthenticationBloc(this.signUpUseCase, this.emailVerifyUseCase,
      this.resendOtpEmailUseCase, this.googleSignInUseCase,
      this.emailAndPasswordSignInUseCase, this.forgetPasswordUseCase,
      this.verifyResetPasswordUseCase, this.storeCredentialsUseCase,
      this.getStoredCredentialsUseCase, this.authenticateWithBiometricsUseCase,
      this.isBiometricSupportedUseCase, this.clearCredentialsUseCase,
      this.getUserDataUseCase, this.logOutUseCase, ) : super(AuthenticationState()) {
    on<CountryCodeChangedEvent>((event, emit) {
      emit(state.copyWith(selectedCode: event.selectedCode));
    });
    on<ShowPasswordEvent>((event, emit) {
      emit(state.copyWith(showPassword: !state.showPassword));
    });
    on<ShowResetPasswordEvent>((event, emit) {
      emit(state.copyWith(showResetPassword: !state.showResetPassword));
    });
    on<ShowConfirmPasswordEvent>((event, emit) {
      emit(state.copyWith(showConfirmPassword: !state.showConfirmPassword));
    });
    on<ShowLoginPasswordEvent>((event, emit) {
      emit(state.copyWith(showLoginPassword: !state.showLoginPassword));
    });
    on<SignUpEvent>((event, emit) async {
      emit(state.copyWith(signUpAuthenticationState: SignUpAuthenticationState.loading));
      final result= await signUpUseCase(UserData(
          userId: '',
          name: event.name,
          email: event.email,
          password: event.password,
          phone: event.phone,
          profile: '', cover: '',bio: '___bio___'),NoParameters());
      result.fold(
              (l)=> emit(state.copyWith(
              signUpAuthenticationState: SignUpAuthenticationState.error,
              errorSignUpMessage:l.message
          )),
              (r)
              {emit(state.copyWith(
                signUpAuthenticationState: SignUpAuthenticationState.preVerify,
              ));
              add(EmailOTPStarted());
              });


    });
    on<EmailOTPStarted>((event, emit) {
      _timer?.cancel();
      emit(state.copyWith(verificationSecondsRemaining: state.verificationSecondsRemaining));
      _timer = Timer.periodic(Duration(seconds: 1), (timer) {
        if (state.verificationSecondsRemaining == 0) {
          _timer?.cancel();
        } else {
          add(EmailOTPTick());
        }
      });
    });
    on<LogOutEvent>((event, emit) async {
      final oldBiometricSupport = state.isBiometricSupported;
      final oldLocalData = state.localData;
      final oldFingerPrintState = state.fingerprintAuthStatus;
      emit(state.copyWith(logoutStates: LogoutStates.loading,logoutError: ''));
        final result=await logOutUseCase(NoParameters(),NoParameters());
        result.fold(
            (l)=>
                emit(state.copyWith(
                    logoutStates: LogoutStates.error,logoutError: l.message))
            , (r){
              emit(AuthenticationState.initial(localData: oldLocalData,localDataState: LocalDataState.initial
                  ,isBiometricSupported:oldBiometricSupport,fingerprintAuthStatus:oldFingerPrintState  ));
          emit(state.copyWith(
            logoutStates: LogoutStates.loaded,
            logoutError: '',
          ));
          CacheHelper.saveData(key: 'isLoggedIn',value:false );

        },
        );

    });
    on<EmailOTPTick>((event, emit) {
      emit(state.copyWith(verificationSecondsRemaining: state.verificationSecondsRemaining - 1));
    });
    on<EmailOTPChanged>((event, emit) {
      emit(state.copyWith(emailOtpCode: event.code, ));
    });
    on<EmailOTPVerifyPressed>((event, emit) async {
      emit(state.copyWith(emailVerificationState: EmailVerificationState.loading,
      emailVerificationErrorMessage: ''));
      final result= await emailVerifyUseCase(EmailVerificationParameters(event.email, event.code),
          UserDataParameters(event.email, '', event.name, event.phone, event.password, '', ''));
      result.fold(
              (l)=> emit(state.copyWith(
              emailVerificationState: EmailVerificationState.error,
              emailVerificationErrorMessage:l.message
          )),
              (r)=>emit(state.copyWith(
                emailVerificationState: EmailVerificationState.verified,
                signUpAuthenticationState: SignUpAuthenticationState.loaded

          )));

    });
    on<EmailOTPResendPressed>((event, emit) async {
      emit(state.copyWith(emailVerificationState: EmailVerificationState.loading,emailVerificationErrorMessage: ''));
      final result= await resendOtpEmailUseCase(event.email,NoParameters());
      result.fold(
              (l)=> emit(state.copyWith(
              emailVerificationState: EmailVerificationState.error,
              emailVerificationErrorMessage:l.message
          )),
              (r){emit(state.copyWith(
            emailVerificationState: EmailVerificationState.codeSent,));
              add(EmailOTPStarted());
              });
    });
    on<GetUserDataEvent>((event, emit) async {
      final result= await getUserDataUseCase(NoParameters(),NoParameters());
      result.fold(
              (l)=> emit(state.copyWith(
              signInAuthenticationErrorMessage:l.message
          )),
              (r){
            emit(state.copyWith(userData: r,));
              });
    });
    on<SignInWithGoogleEvent>((event, emit) async {
      emit(state.copyWith(signInAuthenticationState: SignInAuthenticationState.loading,signInAuthenticationErrorMessage: ''));
      final result= await googleSignInUseCase(NoParameters(),NoParameters());
      result.fold(
              (l)=> emit(state.copyWith(
                  signInAuthenticationState: SignInAuthenticationState.googleError,
                  signInAuthenticationErrorMessage:l.message
          )),
              (r){
                emit(state.copyWith(
                signInAuthenticationState: SignInAuthenticationState.google,));
                add(GetUserDataEvent());
                CacheHelper.saveData(key: 'isLoggedIn',value:true );
      });
    });
    on<SignInWithEmailAndPasswordEvent>((event, emit) async {
      emit(state.copyWith(signInAuthenticationState: SignInAuthenticationState.loading,signInAuthenticationErrorMessage: ''));
      final result= await emailAndPasswordSignInUseCase(event.signInParameters,NoParameters());
      result.fold(
              (l)=> emit(state.copyWith(
              signInAuthenticationState: SignInAuthenticationState.error,
              signInAuthenticationErrorMessage:l.message
          )),
              (r){
                add(GetUserDataEvent());
                emit(state.copyWith(
                 signInAuthenticationState: SignInAuthenticationState.loaded,
                  fingerprintAuthStatus: FingerprintAuthStatus.initial,));
                CacheHelper.saveData(key: 'isLoggedIn',value:true );
              });    });
    on<ForgetPasswordEvent>((event, emit) async {
      emit(state.copyWith(resetPasswordAuthenticationState: ResetPasswordAuthenticationState.loading,resetPasswordAuthenticationErrorMessage: ''));
      final result= await forgetPasswordUseCase( event.email,NoParameters());
      result.fold(
              (l)=> emit(state.copyWith(
                  resetPasswordAuthenticationState: ResetPasswordAuthenticationState.error,
              resetPasswordAuthenticationErrorMessage:l.message
          )),
              (r) {
                final now = DateTime.now();
                final verificationSecondsRemaining = r.expiresAt.difference(now).inSeconds;
                emit(state.copyWith(
              resetPasswordAuthenticationState: ResetPasswordAuthenticationState.codeSent,
              resetPasswordAuthenticationErrorMessage: '',
                emailOtpCode: r.code,
                verificationSecondsRemaining: verificationSecondsRemaining
              ));
              add(EmailOTPStarted());
              });

    });
    on<VerifyResetPasswordEvent>((event, emit) async {
      emit(state.copyWith(resetPasswordAuthenticationState: ResetPasswordAuthenticationState.loading,resetPasswordAuthenticationErrorMessage: ''));
      final result= await verifyResetPasswordUseCase(event.resetPasswordVerificationParameters,NoParameters());
      result.fold(
              (l)=> emit(state.copyWith(
                  resetPasswordAuthenticationState: ResetPasswordAuthenticationState.error,
                  resetPasswordAuthenticationErrorMessage:l.message
              )),
              (r)=>emit(state.copyWith(
                  resetPasswordAuthenticationState: ResetPasswordAuthenticationState.verified,
                  resetPasswordAuthenticationErrorMessage: ''
              )));
    });
    on<ClearCredentialsEvent>((event, emit) async {
      emit(state.copyWith(localDataState: LocalDataState.loading,localDataErrorMessage:''));
      final result = await clearCredentialsUseCase(NoParameters(),NoParameters());
        result.fold(
              (l) =>emit(state.copyWith(localDataState: LocalDataState.error,
                  localDataErrorMessage:l.message)),
              (r) => emit(state.copyWith(localDataState: LocalDataState.clear,
                  localDataErrorMessage:'')),
        );
    });
    on<StoreCredentialsEvent>((event, emit) async {
      emit(state.copyWith(localDataState: LocalDataState.loading,localDataErrorMessage:''));
      final result = await storeCredentialsUseCase(
        FingerprintAuthEntity(
          email: event.email,
          password: event.password,
        ),NoParameters()
      );
      result.fold(
            (l) => emit(state.copyWith(localDataState: LocalDataState.error,
                localDataErrorMessage:l.message)),
            (r) => emit(state.copyWith(
              localDataState: LocalDataState.stored,
              localDataErrorMessage:'',
              localData: FingerprintAuthEntity(
                email: event.email,
                password: event.password,
              )
        )),
      );
    });
    on<SignInWithFingerprintEvent>((event, emit) async {
      emit(state.copyWith(fingerprintAuthStatus: FingerprintAuthStatus.loading,fingerprintAuthErrorMessage: ''));
      final authResult = await authenticateWithBiometricsUseCase(NoParameters(),NoParameters());
       authResult.fold(
            (l) => emit(state.copyWith(
          fingerprintAuthStatus: FingerprintAuthStatus.failure,
              fingerprintAuthErrorMessage: l.message,
        )),
            (r) async {
              final email=state.localData!.email;
              final password=state.localData!.password;
              if (email != null&&password!=null) {
                add(SignInWithEmailAndPasswordEvent(SignInParameters(email,password)));
              }
              emit(state.copyWith(fingerprintAuthStatus: FingerprintAuthStatus.success,fingerprintAuthErrorMessage: ''));
            },
      );
    });
    on<CheckBiometricSupportEvent>((event, emit) async {

      final result = await isBiometricSupportedUseCase(NoParameters(), NoParameters());
      result.fold(
            (l) => emit(state.copyWith(isBiometricSupported: false,biometricAuthError:l.message )),
            (r) => emit(state.copyWith(isBiometricSupported: r, showFingerprintDialog: r)),
      );
    });
    on<GetStoredCredentialsEvent>((event, emit) async {
      emit(state.copyWith(localDataState: LocalDataState.loading,localDataErrorMessage: '',localData: null));
      final result = await getStoredCredentialsUseCase(NoParameters(), NoParameters());
      result.fold(
            (l) => emit(state.copyWith(localDataErrorMessage:  l.message,localDataState: LocalDataState.error,localData: null)),
            (r){
              emit(state.copyWith(localDataErrorMessage:  ''
                ,localDataState: LocalDataState.get,localData: r,));

            }
      );
    });
    on<SetNavigatedEvent>((event, emit) {
      emit(state.copyWith(isNavigated: true));
    });


  }

}
