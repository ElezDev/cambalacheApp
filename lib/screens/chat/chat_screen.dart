import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../models/conversation.dart';
import '../../providers/auth_provider.dart';
import '../../services/conversation_service.dart';
import '../../services/realtime_service.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/common/rating_avatar.dart';
import '../../widgets/navigation/app_bottom_nav.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  final _service = ConversationService();
  List<Conversation> _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await _service.fetchConversations();
      if (mounted) setState(() {
        _conversations = list;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        AppToast.error(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainShell(
      currentIndex: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Mensajes',
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.forestDeep,
                    ),
                  )
                : _conversations.isEmpty
                    ? Center(
                        child: Text(
                          'Sin conversaciones aún',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: _conversations.length,
                        separatorBuilder: (_, __) =>
                            const Divider(color: AppColors.divider),
                        itemBuilder: (_, i) {
                          final conv = _conversations[i];
                          final other = conv.otherUser;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: UserAvatar(
                              name: other?.name ?? '',
                              imageUrl: other?.avatarUrl,
                              radius: 24,
                            ),
                            title: Text(
                              other?.name ?? 'Usuario',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              conv.latestMessage?.content ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            onTap: () => context.push('/chats/${conv.id}'),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class ChatDetailScreen extends StatefulWidget {
  const ChatDetailScreen({super.key, required this.conversationId});

  final int conversationId;

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _service = ConversationService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  List<Message> _messages = [];
  bool _loading = true;

  int? get _myUserId => context.read<AuthProvider>().user?.id;

  @override
  void initState() {
    super.initState();
    _load();
    RealtimeService.instance.subscribeToConversation(widget.conversationId);
    RealtimeService.instance.onMessage = _onRealtimeMessage;
  }

  @override
  void dispose() {
    if (RealtimeService.instance.onMessage == _onRealtimeMessage) {
      RealtimeService.instance.onMessage = null;
    }
    RealtimeService.instance.unsubscribeFromConversation(widget.conversationId);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onRealtimeMessage(Message message) {
    if (!mounted) return;
    if (_messages.any((m) => m.id == message.id)) return;
    if (message.sender?.id == _myUserId) return;

    setState(() => _messages.add(message));
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent + 80,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _load() async {
    try {
      final messages = await _service.fetchMessages(widget.conversationId);
      if (mounted) {
        setState(() {
          _messages = messages;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    try {
      final msg = await _service.sendMessage(
        conversationId: widget.conversationId,
        content: text,
      );
      setState(() => _messages.add(msg));
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final otherUser = _messages
        .map((m) => m.sender)
        .where((s) => s != null)
        .firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(
              name: otherUser?.name ?? '',
              imageUrl: otherUser?.avatarUrl,
              radius: 18,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherUser?.name ?? 'Chat',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (otherUser != null)
                  StarRating(rating: otherUser.reputationScore, size: 11),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.forestDeep,
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final msg = _messages[i];
                      final isMine = msg.sender?.id == _myUserId;
                      return MessageBubble(message: msg, isMine: isMine);
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Escribe un mensaje...',
                      filled: true,
                      fillColor: AppColors.surfaceSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.forestDeep,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      PhosphorIconsLight.paperPlaneRight,
                      color: AppColors.cream,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
