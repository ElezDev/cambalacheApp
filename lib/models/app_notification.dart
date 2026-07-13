enum NotificationType {
  proposalReceived,
  proposalAccepted,
  proposalRejected,
  proposalCompleted,
  newMessage,
  reviewReceived,
  itemViewed,
  followerReceived,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.data,
  });

  final int id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? data;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int,
      type: _typeFromApi(json['type'] as String? ?? ''),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now(),
      isRead: json['is_read'] as bool? ?? json['read_at'] != null,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  static NotificationType _typeFromApi(String type) {
    return switch (type) {
      'proposal_received' => NotificationType.proposalReceived,
      'proposal_accepted' => NotificationType.proposalAccepted,
      'proposal_rejected' => NotificationType.proposalRejected,
      'proposal_completed' => NotificationType.proposalCompleted,
      'new_message' => NotificationType.newMessage,
      'review_received' => NotificationType.reviewReceived,
      'item_viewed' => NotificationType.itemViewed,
      'follower_received' => NotificationType.followerReceived,
      _ => NotificationType.proposalReceived,
    };
  }

  String? get route {
    return switch (type) {
      NotificationType.newMessage => data?['conversation_id'] != null
          ? '/chats/${data!['conversation_id']}'
          : '/chats',
      NotificationType.proposalReceived ||
      NotificationType.proposalAccepted ||
      NotificationType.proposalRejected ||
      NotificationType.proposalCompleted =>
        '/proposals',
      NotificationType.followerReceived => data?['follower_id'] != null
          ? '/users/${data!['follower_id']}'
          : data?['user_id'] != null
              ? '/users/${data!['user_id']}'
              : '/notifications',
      _ => null,
    };
  }
}
