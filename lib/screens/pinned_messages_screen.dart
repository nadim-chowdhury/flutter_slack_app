import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';
import '../models/message_model.dart';
import '../widgets/message_bubble.dart';

class PinnedMessagesScreen extends StatelessWidget {
  final String channelId;

  const PinnedMessagesScreen({Key? key, required this.channelId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final chatService = Provider.of<ChatService>(context);
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pinned Messages'),
      ),
      body: StreamBuilder<List<MessageModel>>(
        stream: chatService.getPinnedMessages(channelId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.push_pin, size: 80, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  Text(
                    'No pinned messages',
                    style: TextStyle(fontSize: 20, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final pinnedMessages = snapshot.data!;

          return ListView.builder(
            itemCount: pinnedMessages.length,
            itemBuilder: (context, index) {
              final message = pinnedMessages[index];
              final isMe = message.senderId == authService.currentUser!.uid;

              return MessageBubble(
                message: message,
                isMe: isMe,
                onPin: () => chatService.pinMessage(message.id, false),
              );
            },
          );
        },
      ),
    );
  }
}