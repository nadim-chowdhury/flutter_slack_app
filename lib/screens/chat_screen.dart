// screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../models/channel_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../widgets/message_bubble.dart';
import '../widgets/voice_recorder.dart';
import 'channel_settings_screen.dart';
import 'thread_screen.dart';
import 'pinned_messages_screen.dart';

class ChatScreen extends StatefulWidget {
  final ChannelModel channel;

  const ChatScreen({Key? key, required this.channel}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  bool _showEmojiPicker = false;
  MessageModel? _replyingTo;
  MessageModel? _editingMessage;
  bool _isRecordingVoice = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_onTypingChanged);
  }

  void _onTypingChanged() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final chatService = Provider.of<ChatService>(context, listen: false);
    chatService.setTypingStatus(
      widget.channel.id,
      authService.currentUser!.uid,
      _messageController.text.isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final chatService = Provider.of<ChatService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.channel.name),
            StreamBuilder<List<String>>(
              stream: chatService.getTypingUsers(
                widget.channel.id,
                authService.currentUser!.uid,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  return Text(
                    '${snapshot.data!.length} typing...',
                    style: const TextStyle(fontSize: 12),
                  );
                }
                return Text(
                  '${widget.channel.members.length} members',
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.push_pin),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PinnedMessagesScreen(channelId: widget.channel.id),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Video call feature coming soon!')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ChannelSettingsScreen(channel: widget.channel),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_replyingTo != null) _buildReplyPreview(),
          if (_editingMessage != null) _buildEditingPreview(),
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: chatService.getMessages(widget.channel.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 80, color: Colors.grey[600]),
                        const SizedBox(height: 16),
                        Text(
                          'No messages yet',
                          style:
                              TextStyle(fontSize: 20, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start the conversation!',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                final messages = snapshot.data!;

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe =
                        message.senderId == authService.currentUser!.uid;

                    return MessageBubble(
                      message: message,
                      isMe: isMe,
                      onReply: () => setState(() => _replyingTo = message),
                      onEdit: isMe
                          ? () => setState(() {
                                _editingMessage = message;
                                _messageController.text = message.content;
                              })
                          : null,
                      onDelete: isMe
                          ? () => _deleteMessage(message.id)
                          : null,
                      onReact: (emoji) =>
                          chatService.addReaction(message.id, authService.currentUser!.uid, emoji),
                      onPin: () => chatService.pinMessage(
                          message.id, !message.isPinned),
                      onThread: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ThreadScreen(
                              parentMessage: message,
                              channel: widget.channel,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          if (_showEmojiPicker) _buildEmojiPicker(),
          _buildMessageInput(authService, chatService),
        ],
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.blue.withOpacity(0.1),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Replying to ${_replyingTo!.senderName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  _replyingTo!.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => setState(() => _replyingTo = null),
          ),
        ],
      ),
    );
  }

  Widget _buildEditingPreview() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.orange.withOpacity(0.1),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Editing message',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              setState(() {
                _editingMessage = null;
                _messageController.clear();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(AuthService authService, ChatService chatService) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).appBarTheme.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAttachmentOptions(context, chatService, authService),
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.emoji_emotions_outlined),
                  onPressed: () {
                    setState(() => _showEmojiPicker = !_showEmojiPicker);
                    if (_showEmojiPicker) {
                      FocusScope.of(context).unfocus();
                    }
                  },
                ),
              ),
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              onTap: () {
                if (_showEmojiPicker) {
                  setState(() => _showEmojiPicker = false);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          _messageController.text.isEmpty
              ? IconButton(
                  icon: const Icon(Icons.mic),
                  onPressed: () => _startVoiceRecording(chatService, authService),
                )
              : IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _sendMessage(chatService, authService),
                ),
        ],
      ),
    );
  }

  Widget _buildEmojiPicker() {
    return SizedBox(
      height: 250,
      child: EmojiPicker(
        onEmojiSelected: (category, emoji) {
          _messageController.text += emoji.emoji;
        },
        config: const Config(
          columns: 7,
          emojiSizeMax: 32,
        ),
      ),
    );
  }

  void _showAttachmentOptions(
      BuildContext context, ChatService chatService, AuthService authService) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, chatService, authService);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, chatService, authService);
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: const Text('Choose File'),
              onTap: () {
                Navigator.pop(context);
                _pickFile(chatService, authService);
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Share Location'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Location sharing coming soon!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(
      ImageSource source, ChatService chatService, AuthService authService) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      _showUploadingDialog();
      final url = await chatService.uploadImage(File(image.path));
      Navigator.pop(context);

      if (url != null) {
        await _sendMessage(chatService, authService, imageUrl: url);
      }
    }
  }

  Future<void> _pickFile(
      ChatService chatService, AuthService authService) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      _showUploadingDialog();
      final file = File(result.files.single.path!);
      final fileName = result.files.single.name;
      final url = await chatService.uploadFile(file, fileName);
      Navigator.pop(context);

      if (url != null) {
        await _sendMessage(chatService, authService,
            fileUrl: url, fileName: fileName);
      }
    }
  }

  void _showUploadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Uploading...'),
          ],
        ),
      ),
    );
  }

  Future<void> _startVoiceRecording(
      ChatService chatService, AuthService authService) async {
    final audioFile = await showDialog<File>(
      context: context,
      builder: (context) => const VoiceRecorderDialog(),
    );

    if (audioFile != null) {
      _showUploadingDialog();
      final url = await chatService.uploadAudio(audioFile);
      Navigator.pop(context);

      if (url != null) {
        await _sendMessage(chatService, authService, audioUrl: url);
      }
    }
  }

  Future<void> _sendMessage(
    ChatService chatService,
    AuthService authService, {
    String? imageUrl,
    String? fileUrl,
    String? fileName,
    String? audioUrl,
  }) async {
    if (_editingMessage != null) {
      await chatService.editMessage(_editingMessage!.id, _messageController.text.trim());
      setState(() {
        _editingMessage = null;
        _messageController.clear();
      });
      return;
    }

    final content = _messageController.text.trim();
    if (content.isEmpty && imageUrl == null && fileUrl == null && audioUrl == null) {
      return;
    }

    final mentions = _extractMentions(content);

    final message = MessageModel(
      id: chatService.generateMessageId(),
      channelId: widget.channel.id,
      senderId: authService.currentUser!.uid,
      senderName: authService.currentUser!.displayName ?? 'Unknown',
      senderPhoto: authService.currentUser!.photoURL,
      content: content,
      imageUrl: imageUrl,
      fileUrl: fileUrl,
      fileName: fileName,
      audioUrl: audioUrl,
      timestamp: DateTime.now(),
      replyToId: _replyingTo?.id,
      mentions: mentions,
    );

    await chatService.sendMessage(message);
    _messageController.clear();
    setState(() => _replyingTo = null);
    chatService.setTypingStatus(
        widget.channel.id, authService.currentUser!.uid, false);
  }

  List<String> _extractMentions(String text) {
    final mentions = <String>[];
    final regex = RegExp(r'@(\w+)');
    final matches = regex.allMatches(text);
    for (final match in matches) {
      mentions.add(match.group(1)!);
    }
    return mentions;
  }

  Future<void> _deleteMessage(String messageId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text('Are you sure you want to delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final chatService = Provider.of<ChatService>(context, listen: false);
      await chatService.deleteMessage(messageId);
    }
  }

  @override
  void dispose() {
    _messageController.removeListener(_onTypingChanged);
    _messageController.dispose();
    _scrollController.dispose();
    final authService = Provider.of<AuthService>(context, listen: false);
    final chatService = Provider.of<ChatService>(context, listen: false);
    chatService.setTypingStatus(
        widget.channel.id, authService.currentUser!.uid, false);
    super.dispose();
  }
}