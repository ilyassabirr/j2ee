import 'dart:io';
import 'package:flutter/foundation.dart';

class Config {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api/v1'; // Web (requires CORS setup on backend)
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080/api/v1'; // Android Emulator
    } else {
      return 'http://localhost:8080/api/v1'; // iOS / Desktop
    }
  }
}
