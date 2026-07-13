import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/api_response.dart';
import '../models/app_notification.dart';

class NotificationService {
  final _client = ApiClient.instance;

  Future<({List<AppNotification> notifications, int unreadCount})> fetchNotifications() async {
    final response = await _client.get<Map<String, dynamic>>('/notifications');
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);

    final data = api.data as Map<String, dynamic>;
    final list = data['notifications'] as List<dynamic>? ?? [];

    return (
      notifications: list
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList(),
      unreadCount: data['unread_count'] as int? ?? 0,
    );
  }

  Future<void> markAsRead(int notificationId) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/notifications/$notificationId/read',
    );
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
  }

  Future<void> markAllAsRead() async {
    final response = await _client.post<Map<String, dynamic>>(
      '/notifications/read-all',
    );
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
  }
}
