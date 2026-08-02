import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Local machine LAN IP address: 10.120.184.242
  /// This allows both real physical devices (Android/iOS) and emulators/desktop
  /// to communicate with the Node.js admin backend running on port 5000.
  static const String _lanIp = '10.120.184.242';

  static String get backendUrl {
    if (kIsWeb) return 'http://localhost:5000';
    return 'http://$_lanIp:5000';
  }
}
