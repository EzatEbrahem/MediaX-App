import 'package:dartz/dartz.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Authentication/Data/models/finger_print_authentication_model.dart';
import 'package:social_app/features/Authentication/Data/models/user_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../Domain/entities/finger_print_authentication.dart';
import '../../Domain/entities/reset_password_code_entities.dart';
import '../../Domain/entities/user_entities.dart';
import '../../Domain/repository/base_authentication_repository.dart';
import '../dataSource/local_data_source.dart';
import '../dataSource/remote_data_source.dart';


class AuthenticationRepository extends BaseAuthenticationRepository{
  final BaseAuthenticationRemoteDataSource baseAuthenticationRemoteDataSource;
  final BaseLocalDataSource baseLocalDataSource;

  AuthenticationRepository(this.baseAuthenticationRemoteDataSource, this.baseLocalDataSource);
  @override
  Future<Either<Failure, UserData>> emailAndPasswordSignInAuthentication(SignInParameters parameters)async {
   try{
   final result=await baseAuthenticationRemoteDataSource.emailAndPasswordSignInAuthentication(parameters);
   await baseLocalDataSource.cacheUser(result);
     return Right(result.toEntity());
   }on ServerException catch(e){
     return Left(ServerFailure(e.errorMessageModel.statusMessage));
   }
  }


  @override
  Future<Either<Failure, ResetPasswordCode>> forgetPasswordAuthentication(String email) async {
    try{
      final result=await baseAuthenticationRemoteDataSource.forgetPasswordAuthentication(email);
      return Right(result.toEntity());
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, UserData>> googleSignInAuthentication() async {
    try{
      final result=await baseAuthenticationRemoteDataSource.googleSignInAuthentication();
      await baseLocalDataSource.cacheUser(result);
      return Right(result.toEntity());
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> signUpAuthentication(UserData user)async {
    try{
      final result=await baseAuthenticationRemoteDataSource.signUpAuthentication(UserDataModel.fromEntity(user));
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, UserData>> getUserData() async {
    try{
      final result=await baseLocalDataSource.getCachedUser();
      return Right(result!.toEntity());
    }on LocalException catch(e){
      return Left(LocalFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> emailVerifyAuthentication(UserDataParameters user,EmailVerificationParameters param) async {
    try{
      final result=await baseAuthenticationRemoteDataSource.verifyEmailAuthentication(user,param);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> resendOtpEmailAuthentication(String email) async {
    try{
      final result=await baseAuthenticationRemoteDataSource.resendEmailOtpAuthentication(email);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> verifyResetPasswordAuthentication(ResetPasswordVerificationParameters parameters) async {
    try{
      final result=await baseAuthenticationRemoteDataSource.verifyResetPasswordAuthentication(parameters);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, bool>> authenticateWithBiometrics() async {
    try{
      final result=await baseLocalDataSource.authenticateWithBiometrics();
      return Right(result);
    }on LocalException catch(e){
      return Left(LocalFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> clearCredentials() async {
    try{
      final result=await baseLocalDataSource.clearCredentials();
      return Right(result);
    }on LocalException catch(e){
      return Left(LocalFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, FingerprintAuthEntity>> getStoredCredentials() async {
    try{
      final result=await baseLocalDataSource.getStoredCredentials();
      return Right(result.toEntity());
    }on LocalException catch(e){
      return Left(LocalFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, bool>> isBiometricSupported() async {
    try{
      final result=await baseLocalDataSource.isBiometricSupported();
      return Right(result);
    }on LocalException catch(e){
      return Left(LocalFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> storeCredentials(FingerprintAuthEntity parameter) async {
    try{
      final result=await baseLocalDataSource.storeCredentials(FingerprintAuthModel.fromEntity(parameter));
      return Right(result);
    }on LocalException catch(e){
      return Left(LocalFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> logOut() async{
    try{
      final result=await baseAuthenticationRemoteDataSource.logout();
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }


}