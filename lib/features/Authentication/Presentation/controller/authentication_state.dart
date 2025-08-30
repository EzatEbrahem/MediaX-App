import 'package:equatable/equatable.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Authentication/Domain/entities/user_entities.dart';

import '../../Domain/entities/finger_print_authentication.dart';

class AuthenticationState extends Equatable{
  final String selectedCode;
  final List<Map<String, String>> countries;
  final bool showPassword;
  final bool showConfirmPassword;
  final bool showLoginPassword;
  final bool showResetPassword;
  final SignUpAuthenticationState signUpAuthenticationState;
  final String errorSignUpMessage;
  final String emailOtpCode;
  final EmailVerificationState emailVerificationState;
  final String emailVerificationErrorMessage;
  final int verificationSecondsRemaining;
  final SignInAuthenticationState? signInAuthenticationState;
  final UserData? userData;
  final String signInAuthenticationErrorMessage;
  final ResetPasswordAuthenticationState? resetPasswordAuthenticationState;
  final String resetPasswordAuthenticationErrorMessage;
  final bool isBiometricSupported;
  final String biometricAuthError;
  final bool showFingerprintDialog;
  final LocalDataState localDataState;
  final String localDataErrorMessage;
  final FingerprintAuthEntity? localData;
  final FingerprintAuthStatus fingerprintAuthStatus;
  final String fingerprintAuthErrorMessage;
  final bool isNavigated;
  final LogoutStates logoutStates;
  final String logoutError;



  const AuthenticationState({
    this.showPassword=true,
    this.showConfirmPassword=true,
     this.selectedCode='+20',
     this.countries=const [
  {'flag': '🇪🇬', 'code': '+20', 'name': 'Egypt'},
  {'flag': '🇸🇦', 'code': '+966', 'name': 'Saudi Arabia'},
  ],
    this.showLoginPassword=true,
    this.showResetPassword=true,
    this.signUpAuthenticationState= SignUpAuthenticationState.initial,
    this.errorSignUpMessage='',
    this.emailOtpCode='',
    this.emailVerificationState=EmailVerificationState.initial,
    this.emailVerificationErrorMessage='',
    this.verificationSecondsRemaining=150,
    this.signInAuthenticationState=SignInAuthenticationState.initial,
    this.signInAuthenticationErrorMessage='',
    this.resetPasswordAuthenticationState=ResetPasswordAuthenticationState.initial,
    this.resetPasswordAuthenticationErrorMessage='',
    this.isBiometricSupported = false,
    this.biometricAuthError='',
    this.showFingerprintDialog = false,
    this.localDataState = LocalDataState.initial,
    this.localDataErrorMessage = '',
    this.fingerprintAuthStatus = FingerprintAuthStatus.initial,
    this.logoutStates = LogoutStates.initial,
    this.fingerprintAuthErrorMessage = '',
    this.logoutError = '',
    this.localData,
    this.isNavigated=false,
    this.userData,
  });
  factory AuthenticationState.initial({
    bool isBiometricSupported = false,
    FingerprintAuthEntity? localData ,
    LocalDataState localDataState=LocalDataState.initial,
    FingerprintAuthStatus fingerprintAuthStatus = FingerprintAuthStatus.initial,
  }) {
    return AuthenticationState(
      isBiometricSupported: isBiometricSupported,
      fingerprintAuthStatus: fingerprintAuthStatus,
      localData: localData,
      localDataState: localDataState
    );
  }


  AuthenticationState copyWith({
    String? selectedCode,
    List<Map<String, String>>? countries,
    bool? showPassword,
    bool? showConfirmPassword,
    bool? showLoginPassword,
    bool? showResetPassword,
    SignUpAuthenticationState? signUpAuthenticationState,
    String? errorSignUpMessage,
    String? emailOtpCode,
    EmailVerificationState? emailVerificationState,
    String? emailVerificationErrorMessage,
    int? verificationSecondsRemaining,
    SignInAuthenticationState? signInAuthenticationState,
    String? signInAuthenticationErrorMessage ,
    ResetPasswordAuthenticationState? resetPasswordAuthenticationState,
    String? resetPasswordAuthenticationErrorMessage,
    bool? isBiometricSupported,
    bool? isBiometricAuthInProgress,
    String? biometricAuthError,
    bool? showFingerprintDialog,
    LocalDataState? localDataState,
    String? localDataErrorMessage,
    FingerprintAuthStatus? fingerprintAuthStatus,
    String? fingerprintAuthErrorMessage,
    FingerprintAuthEntity? localData,
    bool? isNavigated,
    UserData? userData,
    LogoutStates? logoutStates,
    String? logoutError,

  }) {
    return AuthenticationState(
      selectedCode: selectedCode ?? this.selectedCode,
      countries: countries ?? this.countries,
      showPassword: showPassword??this.showPassword,
      showConfirmPassword: showConfirmPassword??this.showConfirmPassword,
      showLoginPassword: showLoginPassword??this.showLoginPassword,
      showResetPassword: showResetPassword??this.showResetPassword,
      signUpAuthenticationState:  signUpAuthenticationState??this.signUpAuthenticationState,
      errorSignUpMessage: errorSignUpMessage??this.errorSignUpMessage,
      emailOtpCode: emailOtpCode??this.emailOtpCode,
      emailVerificationState: emailVerificationState??this.emailVerificationState,
      emailVerificationErrorMessage: emailVerificationErrorMessage??this.emailVerificationErrorMessage,
      verificationSecondsRemaining: verificationSecondsRemaining??this.verificationSecondsRemaining,
      signInAuthenticationState: signInAuthenticationState??this.signInAuthenticationState,
      signInAuthenticationErrorMessage: signInAuthenticationErrorMessage??this.signInAuthenticationErrorMessage,
      resetPasswordAuthenticationState:  resetPasswordAuthenticationState??this.resetPasswordAuthenticationState,
      resetPasswordAuthenticationErrorMessage: resetPasswordAuthenticationErrorMessage??this.resetPasswordAuthenticationErrorMessage,
      isBiometricSupported: isBiometricSupported ?? this.isBiometricSupported,
      biometricAuthError: biometricAuthError??this.biometricAuthError,
      showFingerprintDialog: showFingerprintDialog ?? this.showFingerprintDialog,
      localDataState: localDataState ?? this.localDataState,
      localDataErrorMessage:localDataErrorMessage??this.localDataErrorMessage,
      fingerprintAuthStatus:fingerprintAuthStatus??this.fingerprintAuthStatus ,
      fingerprintAuthErrorMessage: fingerprintAuthErrorMessage??this.fingerprintAuthErrorMessage,
      localData: localData??this.localData,
      isNavigated: isNavigated ?? this.isNavigated,
      userData: userData ?? this.userData,
      logoutStates: logoutStates ?? this.logoutStates,
      logoutError: logoutError ?? this.logoutError,

    );
   }

  @override
  List<Object?> get props => [selectedCode,countries,showPassword,showConfirmPassword,
    showLoginPassword,showResetPassword,signUpAuthenticationState,errorSignUpMessage,emailOtpCode,
    emailVerificationState,emailVerificationErrorMessage,verificationSecondsRemaining,
    signInAuthenticationState,signInAuthenticationErrorMessage,resetPasswordAuthenticationState,
    resetPasswordAuthenticationErrorMessage,isBiometricSupported,fingerprintAuthStatus,
    biometricAuthError,showFingerprintDialog,localDataErrorMessage,localDataState,fingerprintAuthErrorMessage,
    localData,isNavigated,userData,logoutError,logoutStates

  ];
}