import 'package:flutter/foundation.dart';

class LogUtil {
  void log(Object? object) {
    if (kDebugMode) {
      print("ChatApp_Log: $object");
    }
  }
}
