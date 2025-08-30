import 'package:supabase_flutter/supabase_flutter.dart';

import 'error_message_model.dart';

class ServerException implements AuthException {
  final ErrorMessageModel errorMessageModel;
  const ServerException({
    required this.errorMessageModel,
  });

  @override
  String get message => errorMessageModel.statusMessage.toString();

  @override
  String? get statusCode => errorMessageModel.statusCode.toString();

  @override
  String? get code => errorMessageModel.statusCode.toString();
}
class LocalException implements Exception {
  final ErrorMessageModel errorMessageModel;
  const LocalException({
    required this.errorMessageModel,
  });

  @override
  String toString() => errorMessageModel.statusMessage;
}

