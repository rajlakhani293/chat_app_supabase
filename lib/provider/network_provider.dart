import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:http/http.dart' as http;

class NetworkProvider extends ChangeNotifier {
  bool _isConnected = true;
  bool _isWeak = false;

  bool get isConnected => _isConnected;
  bool get isWeak => _isWeak;

  NetworkProvider() {
    _checkInternet();
    InternetConnection().onStatusChange.listen((status) {
      _checkInternet();
    });
  }

  Future<void> _checkInternet() async {
    final result = await InternetConnection().hasInternetAccess;
    _isConnected = result;
    notifyListeners();

    // if connected, test for speed
    if (result) {
      _checkWeakConnection();
    }
  }

  Future<void> _checkWeakConnection() async {
    try {
      final stopwatch = Stopwatch()..start();
      final response = await http
          .get(Uri.parse("https://www.google.com"))
          .timeout(const Duration(seconds: 10));
      stopwatch.stop();

      if (response.statusCode == 200 && stopwatch.elapsedMilliseconds > 4000) {
        // took more than 4 seconds => consider weak
        _isWeak = true;
        notifyListeners();
      } else {
        _isWeak = false;
        notifyListeners();
      }
    } catch (e) {
      _isWeak = true;
      notifyListeners();
    }
  }

  Future<void> retry() => _checkInternet();
}
