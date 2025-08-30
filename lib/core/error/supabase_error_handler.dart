import 'package:supabase_flutter/supabase_flutter.dart';
import 'error_message_model.dart';
import 'exceptions.dart';

class SupabaseErrorHandler {
  static const emailInUseCodes = {'user_already_exists', 'email_exists',};
  static const invalidEmailCodes = {'invalid_email','email_not_found'};
  static const weakPasswordCodes = {'weak_password'};
  static const invalidCredentialsCodes = {'invalid_login', 'invalid_credentials'};

  static const jwtExpiredPhrases = {'jwt expired', 'invalid jwt'};

  static void handleAuthError(AuthException e) {
    final code = e.code?.toLowerCase() ?? '';
    final message = e.message.toLowerCase();

    if (emailInUseCodes.contains(code)) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'EMAIL_IN_USE',
          statusMessage: 'This email is already registered. Try to sign in instead.',
        ),
      );
    } else if(e.code=='EMAIL_EXISTS_PASSWORD'){
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'EMAIL_EXISTS_PASSWORD',
          statusMessage: 'This email is registered with Email & Password. Please sign in with your password.',
        ),
      );

    }else if(e.code=='EMAIL_EXISTS_GOOGLE'){
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'EMAIL_EXISTS_GOOGLE',
          statusMessage: 'This email is already registered with Google. Please sign in with Google.',
        ),
      );
    }else if(e.code=='USE_GOOGLE_SIGNIN'||e.code=='GOOGLE_ACCOUNT'){
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'USE_GOOGLE_SIGNIN',
          statusMessage: 'This account was created with Google. Please sign in with Google.',
        ),
      );
    }
    else if (e.message.toLowerCase().contains('invalid login credentials')) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'INVALID_PASSWORD',
          statusMessage: 'Incorrect password. Please try again.',
        ),
      );
    }
    else if (invalidEmailCodes.contains(code) || message.contains('invalid email')) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'INVALID_EMAIL',
          statusMessage: 'No account found for this email',
        ),
      );
    } else if (weakPasswordCodes.contains(code) || message.contains('weak password')) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'WEAK_PASSWORD',
          statusMessage: 'Password is too weak.',
        ),
      );
    } else if (invalidCredentialsCodes.contains(code) || message.contains('invalid login')) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'INVALID_CREDENTIALS',
          statusMessage: 'Invalid email or password.',
        ),
      );
    } else if (isSessionExpiredError(e)) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'SESSION_EXPIRED',
          statusMessage: 'Your session has expired. Please login again.',
        ),
      );
    } else {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNKNOWN_ERROR',
          statusMessage: 'Something went wrong, please try again later.',
        ),
      );
    }
  }

  static void handleDatabaseError(PostgrestException e) {
    throw ServerException(
      errorMessageModel: ErrorMessageModel(
        statusCode: e.code ?? 'DB_ERROR',
        statusMessage: 'Database error: ${e.message}',
      ),
    );
  }
  static bool isSessionExpiredError(AuthException e) {
    final msg = e.message.toLowerCase();
    return jwtExpiredPhrases.any((phrase) => msg.contains(phrase));
  }
}
