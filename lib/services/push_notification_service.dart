import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../core/network/api_client.dart';
import 'device_token_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background: ${message.messageId}');
}

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final DeviceTokenService _deviceTokenService = DeviceTokenService();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  GoRouter? _router;
  String? _currentToken;
  bool _initialized = false;

  void attachRouter(GoRouter router) {
    _router = router;
  }

  Future<void> init() async {
    if (_initialized) return;

    await _setupLocalNotifications();
    await _requestPermission();

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final token = await _messaging.getToken();
    _currentToken = token;

    _messaging.onTokenRefresh.listen((newToken) async {
      _currentToken = newToken;
      await syncTokenWithBackend();
    });

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }

    _initialized = true;
  }

  Future<void> syncTokenWithBackend() async {
    if (!ApiClient.instance.isAuthenticated || _currentToken == null) {
      return;
    }

    try {
      await _deviceTokenService.register(token: _currentToken!);
    } catch (e) {
      debugPrint('No se pudo registrar el token FCM: $e');
    }
  }

  Future<void> unregisterTokenFromBackend() async {
    if (_currentToken == null || !ApiClient.instance.isAuthenticated) {
      return;
    }

    try {
      await _deviceTokenService.unregister(token: _currentToken!);
    } catch (e) {
      debugPrint('No se pudo eliminar el token FCM: $e');
    }
  }

  Future<void> clearOnLogout() async {
    await unregisterTokenFromBackend();
    await _messaging.deleteToken();
    _currentToken = null;
  }

  Future<void> _requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (Platform.isIOS) {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  Future<void> _setupLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _router?.go(payload);
        }
      },
    );

    if (Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        'cambalachate_default',
        'Cambaláchate',
        description: 'Notificaciones de propuestas y mensajes',
        importance: Importance.high,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final route = _routeFromData(message.data);

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'cambalachate_default',
          'Cambaláchate',
          channelDescription: 'Notificaciones de propuestas y mensajes',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: route,
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    final route = _routeFromData(message.data);
    if (route != null) {
      _router?.go(route);
    }
  }

  String? _routeFromData(Map<String, dynamic> data) {
    final type = data['type'] as String?;

    switch (type) {
      case 'new_message':
        final conversationId = data['conversation_id'];
        if (conversationId != null) {
          return '/chats/$conversationId';
        }
        return '/chats';
      case 'proposal_received':
      case 'proposal_accepted':
      case 'proposal_rejected':
      case 'proposal_completed':
        return '/proposals';
      case 'follower_received':
        final followerId = data['follower_id'] ?? data['user_id'];
        if (followerId != null) {
          return '/users/$followerId';
        }
        return '/notifications';
      default:
        return '/notifications';
    }
  }
}
