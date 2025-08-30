import 'dart:convert';
import 'dart:io';
import 'package:collection/collection.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/error_message_model.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/supabase_error_handler.dart';
import '../../Domain/repository/base_authentication_repository.dart';
import '../models/reset_password_code_model.dart';
import '../models/user_model.dart';

abstract class BaseAuthenticationRemoteDataSource{
  Future<void> signUpAuthentication(UserDataModel user);
  Future<UserDataModel> emailAndPasswordSignInAuthentication(SignInParameters parameters);
  Future<UserDataModel> googleSignInAuthentication();
  Future<void> verifyResetPasswordAuthentication(ResetPasswordVerificationParameters parameters);
  Future<ResetPasswordCodeModel> forgetPasswordAuthentication(String email);
  Future<void> storeUserData(UserDataModel user,AccountProvider provider);
  Future<UserDataModel> getUserData();
  Future<void> verifyEmailAuthentication(UserDataParameters user ,EmailVerificationParameters param);
  Future<void> resendEmailOtpAuthentication(String email);
  Future<void> logout();


}
class AuthenticationRemoteDataSource extends BaseAuthenticationRemoteDataSource{
  @override
  Future<UserDataModel> emailAndPasswordSignInAuthentication(SignInParameters parameters)async {
    try {
      final supaBase=Supabase.instance.client;
      if (supaBase.auth.currentUser != null) {
        await supaBase.auth.signOut();
      }
      final existingUser = await supaBase
          .from('users')
          .select()
          .eq('email', parameters.email)
          .maybeSingle();
      if (existingUser == null) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'EMAIL_NOT_FOUND',
            statusMessage: 'No account found for this email',
          ),
        );
      }
      final provider = await getAuthProviderForEmail(parameters.email);
      if (provider == AccountProvider.google) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'USE_GOOGLE_SIGNIN',
            statusMessage: 'This account was created with Google. Please sign in with Google.',
          ),
        );
      }
    final response=await supaBase.auth.signInWithPassword(email: parameters.email, password: parameters.password);
      if (response.user != null) {
        final userData = await getUserData();
        await saveFcmToken();
        return userData;
      }
      else {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: '',
            statusMessage: 'login failed',
          ),
        );
      }

    }on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
      rethrow;
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
      rethrow;
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong: try again later',
        ),
      );
    }
  }

  @override
  Future<UserDataModel> googleSignInAuthentication() async {
    try {
      final supaBase = Supabase.instance.client;
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile','openid'],
        serverClientId:dotenv.env['GOOGLE_WEB_CLIENT_ID'], // من Google Cloud Console
      );
      await googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'GOOGLE_SIGNIN_FAILED',
            statusMessage: 'Google Sign-In failed. Please try again.',
          ),
        );
      }

      final googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null || googleAuth.accessToken == null) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: '',
            statusMessage: 'Google authentication token is missing',
          ),
        );
      }
      final provider = await getAuthProviderForEmail(googleUser.email);

      if (provider == AccountProvider.email) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'EMAIL_EXISTS_PASSWORD',
            statusMessage: 'This email is registered with Email & Password. Please sign in with your password.',
          ),
        );
      }
      final userCredential = await supaBase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken!,
        accessToken: googleAuth.accessToken,
      );
      final user = userCredential.user;

      if (user != null) {
        final existing = await supaBase
            .from('users')
            .select()
            .eq('email', user.email??'')
            .maybeSingle();
        if (existing != null) {
          final userData = UserDataModel.fromJson(existing);
        await saveFcmToken();
        return userData;
        }
        final metadata = user.userMetadata ?? {};
        final userData=UserDataModel(
          password: '',
          userId: user.id,
          name: metadata['full_name'] ?? user.email!.split('@')[0],
          email: user.email ?? '',
          phone:'' ,
          profile: metadata['avatar_url'] ?? '',
          cover: '', bio: '___bio___',
        );
        await storeUserData(userData,AccountProvider.google);
        final storedUser = await getUserData();
        await saveFcmToken();
        return storedUser;
      }
      else {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: '',
            statusMessage: 'Google login failed',
          ),
        );
      }
    } on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
      rethrow;
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
      rethrow;
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong during Google Sign-In.',
        ),
      );
    }
  }

  @override
  Future<void> signUpAuthentication(UserDataModel user) async {
    try {
      final supaBase = Supabase.instance.client;
      final provider = await getAuthProviderForEmail(user.email);
      if (provider == AccountProvider.google) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'EMAIL_EXISTS_GOOGLE',
            statusMessage: 'This email is already registered with Google. Please sign in with Google.',
          ),
        );
      }

      if (provider == AccountProvider.email) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'EMAIL_EXISTS',
            statusMessage: 'This email is already registered. Try to sign in instead.',
          ),
        );
      }

      await supaBase.auth.signUp(
        email: user.email,
        password: user.password,
        data: {
          'name': user.name,
          'phone': user.phone,
        },
      );
    }on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong: tray again later',
        ),
      );
    }
  }

  @override
  Future<UserDataModel> getUserData()async {
    try {
      final supaBase=Supabase.instance.client;
      final userId=supaBase.auth.currentUser!.id;
      final response = await supaBase.from('users').select().eq('id', userId).single();
      final userData = UserDataModel.fromJson(response);
        return userData;
    }on AuthException {
      throw ServerException(errorMessageModel: ErrorMessageModel(statusCode: '', statusMessage:'load data failed,Tray again to login'));
    }
  }

  @override
  Future<void> storeUserData(UserDataModel user,AccountProvider provider) async {
    try {
      final supaBase = Supabase.instance.client;
      final profileByteData = await rootBundle.load('assets/person.jpg');
      final coverByteData = await rootBundle.load('assets/cover.jpg');
      final tempDir = await getTemporaryDirectory();
      final profilerResult = File('${tempDir.path}/person.jpg');
      final coverResult = File('${tempDir.path}/cover.jpg');
      await profilerResult.writeAsBytes(profileByteData.buffer.asUint8List());
      await coverResult.writeAsBytes(coverByteData.buffer.asUint8List());
      final fileName = user.userId;
      final profileResponse = await supaBase.storage.from('users').upload(
        'profiles/${user.userId}/$fileName.jpg',
        profilerResult,
        fileOptions: FileOptions(cacheControl: '3600', upsert: true),
      );
      final coverResponse = await supaBase.storage.from('users').upload(
        'covers/${user.userId}/$fileName.jpg',
        coverResult,
        fileOptions: FileOptions(cacheControl: '3600', upsert: true),
      );

      if (profileResponse.isNotEmpty && coverResponse.isNotEmpty) {
        final profileUrl = supaBase.storage.from('users')
            .getPublicUrl('profiles/${user.userId}/$fileName.jpg');
        final coverUrl = supaBase.storage.from('users')
            .getPublicUrl('covers/${user.userId}/$fileName.jpg');

        final data = UserDataModel(
          userId: user.userId,
          name: user.name,
          email: user.email,
          phone: user.phone,
          profile: profileUrl,
          cover: coverUrl,
          password: user.password,
          bio: user.bio,
        );

        await supaBase.from('users').insert(data.toMap(provider.name));
      } else {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: '',
            statusMessage: 'Sign up failed',
          ),
        );
      }
    } on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong: try again later',
        ),
      );
    }
  }

  @override
  Future<void> resendEmailOtpAuthentication(String email) async {
    try {
      final supaBase = Supabase.instance.client;
      await supaBase.auth.resend( email:email, type:OtpType.signup,);
    }on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    }
  }

  @override
  Future<void> verifyEmailAuthentication(UserDataParameters user,EmailVerificationParameters param) async {
    if (param.code.length != 6){
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'INVALID_code',
          statusMessage: 'complete code please',
        ),
      );
    }
    try {
      final supaBase = Supabase.instance.client;
     final result= await supaBase.auth.verifyOTP(
        email: param.email,
        token: param.code,
        type: OtpType.email,
      );
      if (result.user!= null) {
        final userData =UserDataModel(
            userId: result.user!.id, name: user.name,
            email: user.email, password: user.password,
            phone: user.phone, profile: user.profile, cover: user.cover, bio: '___bio___') ;
        await storeUserData(userData,AccountProvider.email);
        await supaBase.auth.signOut();
      }
    }on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong: tray again later',
        ),
      );
    }
  }

  @override
  Future<ResetPasswordCodeModel> forgetPasswordAuthentication(String email) async{
    try {
      if (email.isEmpty || !email.contains('@gmail.com') ){
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'INVALID_EMAIL',
            statusMessage: 'Please enter a valid email address.',
          ),
        );
      }
      final existingUser = await Supabase.instance.client
          .from('users')
          .select()
          .eq('email', email)
          .maybeSingle();

      if (existingUser == null) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'EMAIL_NOT_FOUND',
            statusMessage: 'No account found for this email.',
          ),
        );
      }
      final provider = await getAuthProviderForEmail(email);

      if (provider == AccountProvider.google) {
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'GOOGLE_ACCOUNT',
            statusMessage: 'This account was created using Google Sign-In. Please log in with Google.',
          ),
        );
      }
      final response = await http.post(
        Uri.parse('https://hckwunfsphjitmgvdqro.functions.supabase.co/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      if (response.statusCode != 200) {
        final error = jsonDecode(response.body)['error'] ?? 'Unknown error';
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: response.statusCode.toString(),
            statusMessage: error,
          ),
        );
      }
      final data = jsonDecode(response.body);
      final resetModel = ResetPasswordCodeModel.fromJson(data);
      return resetModel;
    }on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
      rethrow;
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
      rethrow;
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong while sending reset code.',
        ),
      );
    }
  }

  @override
  Future<void> verifyResetPasswordAuthentication(ResetPasswordVerificationParameters parameters) async {
    try{
      if (parameters.code.isEmpty && parameters.password.isEmpty ){
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: 'MISSING_FIELDS',
            statusMessage: 'Please enter all required fields.',
          ),
        );
      }
      final response = await http.post(
        Uri.parse(
            'https://hckwunfsphjitmgvdqro.functions.supabase.co/update-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': parameters.email,
          'code': parameters.code,
          'newPassword': parameters.password,
        }),
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw ServerException(
          errorMessageModel: ErrorMessageModel(
            statusCode: response.statusCode.toString(),
            statusMessage: data['error'] ?? 'Password reset failed',
          ),
        );
      }
    }on AuthException catch (e) {
      SupabaseErrorHandler.handleAuthError(e);
      rethrow;
    } on PostgrestException catch (e) {
      SupabaseErrorHandler.handleDatabaseError(e);
      rethrow;
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong while verifying reset code.',
        ),
      );
    }
  }

  @override
  Future<void> logout()async {
    try{
    await  Supabase.instance.client.auth.signOut();
    }on AuthException catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: "",
          statusMessage: e.message,
        ),
      );
    }on PostgrestException catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: "",
          statusMessage: e.message,
        ),
      );
    }
  }
  Future<AccountProvider?> getAuthProviderForEmail(String email) async {
    try {
      final supabase = Supabase.instance.client;
      final existingUser = await supabase
          .from('users')
          .select('provider')
          .eq('email', email)
          .maybeSingle();
      if (existingUser == null) {
        return null;
      }
      final provider = AccountProvider.values.firstWhereOrNull(
            (e) => e.name == existingUser['provider'],
      );

      return provider ?? AccountProvider.email;
    } on PostgrestException catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: e.code ?? "DB_ERROR",
          statusMessage: e.message,
        ),
      );
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: "UNKNOWN_ERROR",
          statusMessage: "Something went wrong while checking provider.",
        ),
      );
    }
  }

  Future<void> saveFcmToken() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    final existing = await supabase
        .from('fcm_tokens')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();
    if (existing == null) {
      await supabase.from('fcm_tokens').insert({
        'user_id': user.id,
        'token': token,
      });
    } else {
      if (existing['token'] != token) {
        await supabase
            .from('fcm_tokens')
            .update({'token': token})
            .eq('id', existing['id']);
      }
    }
  }



}