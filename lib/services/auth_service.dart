
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../../models/api_response.dart';
import '../../models/user.dart';

class AuthService {
  final _client = ApiClient.instance;

  Future<({User user, String token})> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return _parseAuthResponse(response.data);
  }

  Future<({User user, String token})> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? city,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        if (city != null) 'city': city,
      },
    );
    return _parseAuthResponse(response.data);
  }

  Future<User> me() async {
    final response = await _client.get<Map<String, dynamic>>('/auth/me');
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    final data = api.data as Map<String, dynamic>;
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _client.post('/auth/logout');
    } finally {
      await _client.setToken(null);
    }
  }

  Future<({User user, String token})> _parseAuthResponse(
    Map<String, dynamic>? json,
  ) async {
    if (json == null) throw ApiException('Respuesta vacía');
    final api = ApiResponse.fromJson(json, (d) => d);
    if (!api.success || api.data == null) {
      throw ApiException(api.message, errors: api.errors);
    }
    final data = api.data as Map<String, dynamic>;
    final token = data['access_token'] as String;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _client.setToken(token);
    return (user: user, token: token);
  }
}
