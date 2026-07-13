import '../core/utils/json_parsers.dart';
import 'user.dart';

class Message {
  const Message({
    required this.id,
    required this.content,
    this.readAt,
    this.sender,
    this.createdAt,
  });

  final int id;
  final String content;
  final DateTime? readAt;
  final User? sender;
  final DateTime? createdAt;

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: parseInt(json['id']) ?? 0,
      content: json['content'] as String,
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'].toString())
          : null,
      sender: json['sender'] != null
          ? User.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class Conversation {
  const Conversation({
    required this.id,
    this.proposalId,
    this.lastMessageAt,
    this.otherUser,
    this.latestMessage,
    this.createdAt,
  });

  final int id;
  final int? proposalId;
  final DateTime? lastMessageAt;
  final User? otherUser;
  final Message? latestMessage;
  final DateTime? createdAt;

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: parseInt(json['id']) ?? 0,
      proposalId: parseInt(json['proposal_id']),
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.tryParse(json['last_message_at'].toString())
          : null,
      otherUser: json['other_user'] != null
          ? User.fromJson(json['other_user'] as Map<String, dynamic>)
          : null,
      latestMessage: json['latest_message'] != null
          ? Message.fromJson(json['latest_message'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
