import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'router/app_router.dart';
import 'services/auth_service.dart';
import 'services/push_notification_service.dart';
import 'services/realtime_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await PushNotificationService.instance.init();
  runApp(const CambalachateApp());
}

class CambalachateApp extends StatefulWidget {
  const CambalachateApp({super.key});

  @override
  State<CambalachateApp> createState() => _CambalachateAppState();
}

class _CambalachateAppState extends State<CambalachateApp> {
  late final AuthProvider _authProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider(AuthService())..init();
    _router = AppRouter.create(_authProvider);
    PushNotificationService.instance.attachRouter(_router);
    _authProvider.addListener(_onAuthChanged);
    _syncPushTokenIfNeeded();
    _syncRealtimeIfNeeded();
  }

  void _onAuthChanged() {
    _syncPushTokenIfNeeded();
    _syncRealtimeIfNeeded();
  }

  Future<void> _syncRealtimeIfNeeded() async {
    if (!_authProvider.initialized) return;

    if (_authProvider.isAuthenticated && _authProvider.user != null) {
      await RealtimeService.instance.connectForUser(_authProvider.user!.id);
      return;
    }

    await RealtimeService.instance.disconnect();
  }

  Future<void> _syncPushTokenIfNeeded() async {
    if (!_authProvider.initialized || !_authProvider.isAuthenticated) return;
    await PushNotificationService.instance.syncTokenWithBackend();
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    _authProvider.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _authProvider,
      child: MaterialApp.router(
        title: 'Cambaláchate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
