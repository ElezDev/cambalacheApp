import 'dart:io';

abstract final class ApiConfig {
  static const String _hostAndroidEmulator = '192.168.1.3';
  static const String _hostIosSimulator = '192.168.1.3';
  static const int port = 8000;

  static String get baseUrl {
    final host = Platform.isAndroid ? _hostAndroidEmulator : _hostIosSimulator;
    return 'http://$host:$port/api/v1';
  }

  static String get storageUrl {
    final host = Platform.isAndroid ? _hostAndroidEmulator : _hostIosSimulator;
    return 'http://$host:$port/storage';
  }

  static String resolveImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    if (url.startsWith('/storage')) {
      final host = Platform.isAndroid ? _hostAndroidEmulator : _hostIosSimulator;
      return 'http://$host:$port$url';
    }
    return '$storageUrl/$url';
  }
}
