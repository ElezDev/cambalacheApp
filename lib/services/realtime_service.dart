import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../core/constants/realtime_config.dart';
import '../core/network/api_client.dart';
import '../models/app_notification.dart';
import '../models/conversation.dart';

typedef NotificationListener = void Function(AppNotification notification);
typedef MessageListener = void Function(Message message);

class RealtimeService {
  RealtimeService._();

  static final RealtimeService instance = RealtimeService._();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  final Dio _authDio = Dio();

  NotificationListener? onNotification;
  MessageListener? onMessage;

  bool _initialized = false;
  int? _userId;
  final Set<int> _conversationSubscriptions = {};

  Future<void> connectForUser(int userId) async {
    if (_initialized && _userId == userId) return;

    await disconnect();
    _userId = userId;

    await _pusher.init(
      apiKey: RealtimeConfig.pusherKey,
      cluster: RealtimeConfig.pusherCluster,
      onAuthorizer: _authorize,
      onConnectionStateChange: (current, previous) {
        debugPrint('Pusher: $previous -> $current');
      },
      onError: (message, code, error) {
        debugPrint('Pusher error: $message ($code)');
      },
    );

    await _pusher.connect();
    await _pusher.subscribe(
      channelName: 'private-user.$userId',
      onEvent: (event) => _handleUserEvent(event as PusherEvent),
    );

    _initialized = true;
  }

  Future<void> subscribeToConversation(int conversationId) async {
    if (_conversationSubscriptions.contains(conversationId)) return;

    await _pusher.subscribe(
      channelName: 'private-conversation.$conversationId',
      onEvent: (event) => _handleConversationEvent(event as PusherEvent),
    );
    _conversationSubscriptions.add(conversationId);
  }

  Future<void> unsubscribeFromConversation(int conversationId) async {
    if (!_conversationSubscriptions.contains(conversationId)) return;

    await _pusher.unsubscribe(channelName: 'private-conversation.$conversationId');
    _conversationSubscriptions.remove(conversationId);
  }

  Future<void> disconnect() async {
    if (!_initialized) return;

    for (final conversationId in _conversationSubscriptions.toList()) {
      await unsubscribeFromConversation(conversationId);
    }

    if (_userId != null) {
      await _pusher.unsubscribe(channelName: 'private-user.$_userId');
    }

    await _pusher.disconnect();
    _initialized = false;
    _userId = null;
  }

  Future<dynamic> _authorize(
    String channelName,
    String socketId,
    dynamic options,
  ) async {
    final token = ApiClient.instance.token;
    if (token == null) return {};

    final response = await _authDio.post<Map<String, dynamic>>(
      RealtimeConfig.authEndpoint,
      data: {
        'socket_id': socketId,
        'channel_name': channelName,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    return response.data;
  }

  void _handleUserEvent(PusherEvent event) {
    if (event.eventName != 'notification.created') return;

    try {
      final payload = jsonDecode(event.data!) as Map<String, dynamic>;
      final notificationJson = payload['notification'] as Map<String, dynamic>;
      onNotification?.call(AppNotification.fromJson(notificationJson));
    } catch (e) {
      debugPrint('Error parsing notification event: $e');
    }
  }

  void _handleConversationEvent(PusherEvent event) {
    if (event.eventName != 'message.sent') return;

    try {
      final payload = jsonDecode(event.data!) as Map<String, dynamic>;
      final messageJson = payload['message'] as Map<String, dynamic>;
      onMessage?.call(Message.fromJson(messageJson));
    } catch (e) {
      debugPrint('Error parsing message event: $e');
    }
  }
}
