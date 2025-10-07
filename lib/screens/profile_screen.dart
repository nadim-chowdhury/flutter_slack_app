import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _statusController = TextEditingController();
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final authService = Provider.of<AuthService>(context, listen: false);
    _nameController.text = authService.currentUser?.displayName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authService.signOut();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: _imageFile != null
                      ? FileImage(_imageFile!)
                      : authService.currentUser?.photoURL != null
                          ? NetworkImage(authService.currentUser!.photoURL!)
                              as ImageProvider
                          : null,
                  child: _imageFile == null &&
                          authService.currentUser?.photoURL == null
                      ? const Icon(Icons.person, size: 60)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, size: 20),
                      onPressed: _pickImage,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Display Name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _statusController,
            decoration: const InputDecoration(
              labelText: 'Status Message',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.message),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _updateProfile(authService),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Update Profile', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(authService.currentUser?.email ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.shield),
            title: const Text('Privacy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Privacy settings coming soon!')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Notification settings coming soon!')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.color_lens),
            title: const Text('Theme'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Theme settings coming soon!')),
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Chat App Pro',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.chat_bubble, size: 48),
                children: [
                  const Text(
                      'A fully-featured chat application with channels, threads, reactions, and more.'),
                ],
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Help center coming soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _imageFile = File(image.path));
    }
  }

  Future<void> _updateProfile(AuthService authService) async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a display name')),
      );
      return;
    }

    try {
      await authService.updateProfile(
        _nameController.text.trim(),
        _imageFile,
      );

      if (_statusController.text.trim().isNotEmpty) {
        await authService.updateStatusMessage(_statusController.text.trim());
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating profile: $e')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    super.dispose();
  }
}

// firebase_options.dart (You need to generate this from Firebase Console)
// Run: flutterfire configure
// This will generate the firebase_options.dart file automatically

/* 
FIREBASE SETUP INSTRUCTIONS:
================================

1. Go to Firebase Console (https://console.firebase.google.com/)
2. Create a new project or select an existing one
3. Enable Authentication:
   - Go to Authentication > Sign-in method
   - Enable Email/Password
   
4. Create Firestore Database:
   - Go to Firestore Database
   - Create database in production mode
   - Add these rules:
   
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read: if request.auth != null;
         allow write: if request.auth != null && request.auth.uid == userId;
       }
       
       match /channels/{channelId} {
         allow read: if request.auth != null && 
                      request.auth.uid in resource.data.members;
         allow create: if request.auth != null;
         allow update, delete: if request.auth != null && 
                                 request.auth.uid == resource.data.createdBy;
       }
       
       match /messages/{messageId} {
         allow read: if request.auth != null;
         allow create: if request.auth != null;
         allow update, delete: if request.auth != null && 
                                 request.auth.uid == resource.data.senderId;
       }
       
       match /typing/{typingId} {
         allow read, write: if request.auth != null;
       }
     }
   }

5. Create Firebase Storage:
   - Go to Storage
   - Set up storage with default rules
   - Add these rules:
   
   rules_version = '2';
   service firebase.storage {
     match /b/{bucket}/o {
       match /{allPaths=**} {
         allow read: if request.auth != null;
         allow write: if request.auth != null && 
                       request.resource.size < 10 * 1024 * 1024;
       }
     }
   }

6. Install FlutterFire CLI:
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   
7. Configure your Flutter app:
   flutterfire configure
   
8. This will generate firebase_options.dart automatically

ADDITIONAL FEATURES TO IMPLEMENT:
===================================

1. Video Calling: Integrate with Agora or WebRTC
2. Message Search: Implement Algolia or full-text search
3. Push Notifications: Use Firebase Cloud Messaging
4. Read Receipts: Track message read status
5. User Presence: Real-time online/offline status
6. Typing Indicators: Already implemented!
7. File Preview: Add document viewers
8. Message Forwarding: Share messages to other channels
9. Custom Emojis: Allow custom emoji uploads
10. Channel Categories: Organize channels into folders
*/

// Additional Feature: Message Reactions Panel
class ReactionPickerSheet extends StatelessWidget {
  final Function(String) onReactionSelected;

  const ReactionPickerSheet({Key? key, required this.onReactionSelected})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final reactions = [
      '👍', '👎', '❤️', '😂', '😮', '😢', '😡', '🎉',
      '🔥', '👏', '✅', '❌', '💯', '🚀', '👀', '💪'
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'React to message',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: reactions.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  onReactionSelected(reactions[index]);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      reactions[index],
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Additional Feature: User Status Widget
class UserStatusWidget extends StatelessWidget {
  final String status;
  final DateTime lastSeen;

  const UserStatusWidget({
    Key? key,
    required this.status,
    required this.lastSeen,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isOnline = status == 'online';
    final timeDiff = DateTime.now().difference(lastSeen);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: isOnline ? Colors.green : Colors.grey,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          isOnline ? 'Online' : _formatLastSeen(timeDiff),
          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
        ),
      ],
    );
  }

  String _formatLastSeen(Duration diff) {
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return 'Last seen long ago';
  }
}

// Additional Feature: Channel Members Screen
class ChannelMembersScreen extends StatelessWidget {
  final ChannelModel channel;

  const ChannelMembersScreen({Key? key, required this.channel})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${channel.name} Members'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () {
              // Add member functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add member feature coming soon!')),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: channel.members.length,
        itemBuilder: (context, index) {
          final memberId = channel.members[index];
          final authService = Provider.of<AuthService>(context, listen: false);

          return StreamBuilder<UserModel?>(
            stream: authService.getUserStream(memberId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const ListTile(
                  leading: CircleAvatar(child: Icon(Icons.person)),
                  title: Text('Loading...'),
                );
              }

              final user = snapshot.data!;
              final isCreator = memberId == channel.createdBy;

              return ListTile(
                leading: Stack(
                  children: [
                    CircleAvatar(
                      backgroundImage: user.photoURL != null
                          ? NetworkImage(user.photoURL!)
                          : null,
                      child: user.photoURL == null
                          ? Text(user.displayName[0])
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: user.status == 'online'
                              ? Colors.green
                              : Colors.grey,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                title: Row(
                  children: [
                    Text(user.displayName),
                    if (isCreator) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'OWNER',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (user.statusMessage != null)
                      Text(user.statusMessage!),
                    UserStatusWidget(
                      status: user.status,
                      lastSeen: user.lastSeen,
                    ),
                  ],
                ),
                trailing: authService.currentUser!.uid == channel.createdBy &&
                        memberId != channel.createdBy
                    ? PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'remove',
                            child: Row(
                              children: [
                                Icon(Icons.remove_circle, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Remove'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'promote',
                            child: Row(
                              children: [
                                Icon(Icons.star),
                                SizedBox(width: 8),
                                Text('Make Admin'),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'remove') {
                            // Remove member logic
                          } else if (value == 'promote') {
                            // Promote to admin logic
                          }
                        },
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}

// Additional Feature: Message Search in Channel
class ChannelSearchDelegate extends SearchDelegate {
  final String channelId;
  final ChatService chatService;

  ChannelSearchDelegate({required this.channelId, required this.chatService});

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<List<MessageModel>>(
      future: chatService.searchMessages(channelId, query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No messages found'));
        }

        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final message = snapshot.data![index];
            return ListTile(
              leading: CircleAvatar(child: Text(message.senderName[0])),
              title: Text(message.senderName),
              subtitle: Text(
                message.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Text(
                DateFormat('MMM d').format(message.timestamp),
                style: const TextStyle(fontSize: 12),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(child: Text('Search messages in this channel'));
  }
}

// Additional Feature: Rich Link Preview (for URLs in messages)
class LinkPreviewWidget extends StatelessWidget {
  final String url;

  const LinkPreviewWidget({Key? key, required this.url}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.link, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  url,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to open',
                  style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          const Icon(Icons.open_in_new, size: 20),
        ],
      ),
    );
  }
}

// import '../models/channel_model.dart';