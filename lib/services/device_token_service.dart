import 'dart:io';

import '../core/network/api_client.dart';
import '../models/api_response.dart';

class DeviceTokenService {
  final _client = ApiClient.instance;

  Future<void> register({
    required String token,
    String? deviceName,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/device-tokens',
      data: {
        'token': token,
        'device_name': deviceName ?? Platform.operatingSystem,
      },
    );

    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) {
      throw Exception(api.message);
    }
  }

  Future<void> unregister({required String token}) async {
    final response = await _client.delete<Map<String, dynamic>>(
      '/device-tokens',
      data: {'token': token},
    );

    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) {
      throw Exception(api.message);
    }
  }
}
