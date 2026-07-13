import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/api_response.dart';
import '../models/conversation.dart';

class ConversationService {
  final _client = ApiClient.instance;

  Future<List<Conversation>> fetchConversations() async {
    final response =
        await _client.get<Map<String, dynamic>>('/conversations');
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    final list = data['conversations'] as List<dynamic>? ?? [];
    return list
        .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Message>> fetchMessages(int conversationId) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/conversations/$conversationId/messages',
    );
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    final list = data['messages'] as List<dynamic>? ?? [];
    return list
        .map((e) => Message.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Message> sendMessage({
    required int conversationId,
    required String content,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/conversations/$conversationId/messages',
      data: {'content': content},
    );
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    return Message.fromJson(data['message'] as Map<String, dynamic>);
  }
}
