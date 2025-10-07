import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';
import '../models/message_model.dart';
import '../models/channel_model.dart';
import '../widgets/message_bubble.dart';

class ThreadScreen extends StatefulWidget {
  final MessageModel parentMessage;
  final ChannelModel channel;

  const ThreadScreen({
    Key? key,
    required this.parentMessage,
    required this.channel,
  }) : super(key: key);

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final _replyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final chatService = Provider.of<ChatService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thread'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).appBarTheme.backgroundColor,
            child: MessageBubble(
              message: widget.parentMessage,
              isMe: widget.parentMessage.senderId == authService.currentUser!.uid,
              showActions: false,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: chatService.getMessages(widget.channel.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final replies = snapshot.data!
                    .where((m) => m.replyToId == widget.parentMessage.id)
                    .toList();

                if (replies.isEmpty) {
                  return const Center(child: Text('No replies yet'));
                }

                return ListView.builder(
                  itemCount: replies.length,
                  itemBuilder: (context, index) {
                    final reply = replies[index];
                    final isMe = reply.senderId == authService.currentUser!.uid;
                    return MessageBubble(
                      message: reply,
                      isMe: isMe,
                      showActions: false,
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    decoration: const InputDecoration(
                      hintText: 'Reply to thread...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _sendReply(chatService, authService),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendReply(ChatService chatService, AuthService authService) async {
    if (_replyController.text.trim().isEmpty) return;

    final message = MessageModel(
      id: chatService.generateMessageId(),
      channelId: widget.channel.id,
      senderId: authService.currentUser!.uid,
      senderName: authService.currentUser!.displayName ?? 'Unknown',
      senderPhoto: authService.currentUser!.photoURL,
      content: _replyController.text.trim(),
      timestamp: DateTime.now(),
      replyToId: widget.parentMessage.id,
    );

    await chatService.sendMessage(message);
    _replyController.clear();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }
}