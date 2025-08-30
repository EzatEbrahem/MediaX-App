import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

class InternetConnectionService {
  final _controller = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _controller.stream;

  InternetConnectionService() {
    Connectivity().onConnectivityChanged.listen((status) async {
      final hasConnection = await _checkInternetConnection();
      _controller.add(hasConnection);
    });
    _init();
  }
  Future<void> _init() async {
    final hasConnection = await _checkInternetConnection();
    _controller.add(hasConnection);
  }
  Future<bool> _checkInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _controller.close();
  }
  Future<bool> checkNow() async {
    final hasConnection = await _checkInternetConnection();
    _controller.add(hasConnection);
    return hasConnection;
  }

}
