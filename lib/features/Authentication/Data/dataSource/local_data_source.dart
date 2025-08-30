import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:local_auth/local_auth.dart';
import 'package:social_app/core/error/exceptions.dart';
import '../../../../core/error/error_message_model.dart';
import '../models/finger_print_authentication_model.dart';
import '../models/user_model.dart';

abstract class BaseLocalDataSource {
  Future<void> storeCredentials(FingerprintAuthModel parameter);
  Future<FingerprintAuthModel> getStoredCredentials();
  Future<void> clearCredentials();
  Future<bool> isBiometricSupported();
  Future<bool> authenticateWithBiometrics();
  Future<void> cacheUser(UserDataModel user);
  Future<UserDataModel?> getCachedUser();
  Future<void> clearUser();
}

class LocalDataSource implements BaseLocalDataSource {
  final FlutterSecureStorage secureStorage=FlutterSecureStorage();
  final LocalAuthentication auth = LocalAuthentication();

  @override
  Future<void> storeCredentials(FingerprintAuthModel parameter) async {
    try {
      await Future.wait([
        secureStorage.write(key: 'email', value: parameter.email),
        secureStorage.write(key: 'password', value: parameter.password),
      ]);
    } on PlatformException catch (e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: e.code,
          statusMessage: e.message ?? 'Failed to store credentials securely',
        ),
      );
    } catch (e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_LOCAL_ERROR',
          statusMessage: 'Failed to store credentials: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<FingerprintAuthModel> getStoredCredentials() async {

    try {
      final email = await secureStorage.read(key: 'email');
      final password = await secureStorage.read(key: 'password');
      if (email == null || password == null) {
        throw LocalException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'CREDENTIALS_NOT_FOUND',
            statusMessage: 'No stored credentials found',
          ),
        );
      }
      return FingerprintAuthModel(email: email, password: password);
    } on PlatformException catch (e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: e.code,
          statusMessage: e.message ?? 'Failed to retrieve credentials',
        ),
      );
    } catch (e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_LOCAL_ERROR',
          statusMessage: 'Failed to get stored credentials: ${e.toString()}',
          ),

      );
    }
  }

  @override
  Future<void> clearCredentials() async {
    try {
      await Future.wait([
        secureStorage.delete(key: 'email'),
        secureStorage.delete(key: 'password'),
      ]);
    } on PlatformException catch (e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: e.code,
          statusMessage: e.message ?? 'Failed to clear credentials',
        ),
      );
    } catch (e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_LOCAL_ERROR',
          statusMessage: 'Failed to clear credentials: ${e.toString()}',
        ),
      );
    }
  }


  @override
  Future<bool> authenticateWithBiometrics() async {
    try {
      return await auth.authenticate(
          localizedReason: 'Please authenticate to login',
          options: const AuthenticationOptions(biometricOnly: true));

    } catch(e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: '',
          statusMessage: 'please, try again later',
        ),
      );
    }
  }

  @override
  Future<bool> isBiometricSupported() async {
    try{
      final bool canAuthenticateWithBiometrics = await auth.isDeviceSupported();
      if (!canAuthenticateWithBiometrics) {
        throw LocalException(
          errorMessageModel: ErrorMessageModel(
            statusCode: '',
            statusMessage: 'Device is not support biometrics',
          ),
        );
      }
      final List<BiometricType> availableBiometrics =
          await auth.getAvailableBiometrics();

      if (availableBiometrics.isEmpty) {
        throw LocalException(
          errorMessageModel: ErrorMessageModel(
            statusCode: '',
            statusMessage: 'Biometrics is empty, please set up biometrics in device settings',
          ),
        );
      }
      return true;
    }catch(e){
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: '',
          statusMessage: 'please, try again later',
        ),
      );
    }
  }

  @override
  Future<void> cacheUser(UserDataModel user) async {
    final box = await _openBox();
    await box.put('user', user);
  }

  @override
  Future<void> clearUser() async {
    final box = await _openBox();
    await box.delete('user');
  }

  @override
  Future<UserDataModel?> getCachedUser() async {
    final box = await _openBox();
    return box.get('user');
  }
  Future<Box<UserDataModel>> _openBox() async {
    if (!Hive.isBoxOpen('userBox')) {
      return await Hive.openBox<UserDataModel>('userBox');
    }
    return Hive.box<UserDataModel>('userBox');
  }

}