import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../core/utils/app_toast.dart';
import '../models/user.dart';
import '../services/realtime_service.dart';
import '../services/push_notification_service.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _initialized = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get initialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    await ApiClient.instance.init();
    if (ApiClient.instance.isAuthenticated) {
      try {
        _user = await _authService.me();
      } catch (_) {
        await ApiClient.instance.setToken(null);
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final result = await _authService.login(email: email, password: password);
      _user = result.user;
      _error = null;
      notifyListeners();
      await PushNotificationService.instance.syncTokenWithBackend();
      return true;
    } catch (e) {
      _error = friendlyError(e);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? city,
  }) async {
    _setLoading(true);
    try {
      final result = await _authService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        city: city,
      );
      _user = result.user;
      _error = null;
      notifyListeners();
      await PushNotificationService.instance.syncTokenWithBackend();
      return true;
    } catch (e) {
      _error = friendlyError(e);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await PushNotificationService.instance.clearOnLogout();
    await RealtimeService.instance.disconnect();
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  void setUser(User user) {
    _user = user;
    notifyListeners();
  }

  void incrementFollowersCount() {
    if (_user == null) return;
    _user = _user!.copyWith(followersCount: _user!.followersCount + 1);
    notifyListeners();
  }

  Future<void> refreshUser() async {
    try {
      _user = await _authService.me();
      notifyListeners();
    } catch (_) {}
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
