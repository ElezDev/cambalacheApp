import 'dart:io';

abstract final class RealtimeConfig {
  static const String pusherKey = 'd36ac4229a4c3d0e7c63';
  static const String pusherCluster = 'us2';

  static String get authEndpoint {
    final host = Platform.isAndroid ? '192.168.1.3' : '192.168.1.3';
    return 'http://$host:8000/api/broadcasting/auth';
  }
}
