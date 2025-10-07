import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../models/channel_model.dart';
import '../models/user_model.dart';

class CreateChannelScreen extends StatefulWidget {
  const CreateChannelScreen({Key? key}) : super(key: key);

  @override
  State<CreateChannelScreen> createState() => _CreateChannelScreenState();
}

class _CreateChannelScreenState extends State<CreateChannelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isPrivate = false;
  List<UserModel> _selectedMembers = [];
  List<UserModel> _searchResults = [];
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final chatService = Provider.of<ChatService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Channel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () => _createChannel(context, authService, chatService),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Channel Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
              validator: (val) =>
                  val!.isEmpty ? 'Enter a channel name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Private Channel'),
              subtitle:
                  const Text('Only invited members can see this channel'),
              value: _isPrivate,
              onChanged: (val) => setState(() => _isPrivate = val),
            ),
            const SizedBox(height: 16),
            const Text(
              'Add Members',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search users',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (query) async {
                if (query.isNotEmpty) {
                  final results = await chatService.searchUsers(query);
                  setState(() => _searchResults = results);
                } else {
                  setState(() => _searchResults = []);
                }
              },
            ),
            const SizedBox(height: 8),
            if (_searchResults.isNotEmpty)
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final user = _searchResults[index];
                    final isSelected = _selectedMembers.contains(user);
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: user.photoURL != null
                            ? NetworkImage(user.photoURL!)
                            : null,
                        child: user.photoURL == null
                            ? Text(user.displayName[0])
                            : null,
                      ),
                      title: Text(user.displayName),
                      subtitle: Text(user.email),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : null,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedMembers.remove(user);
                          } else {
                            _selectedMembers.add(user);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            if (_selectedMembers.isNotEmpty) ...[
              const Text(
                'Selected Members',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedMembers.map((user) {
                  return Chip(
                    avatar: CircleAvatar(
                      backgroundImage: user.photoURL != null
                          ? NetworkImage(user.photoURL!)
                          : null,
                      child: user.photoURL == null
                          ? Text(user.displayName[0])
                          : null,
                    ),
                    label: Text(user.displayName),
                    onDeleted: () {
                      setState(() => _selectedMembers.remove(user));
                    },
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _createChannel(BuildContext context, AuthService authService,
      ChatService chatService) async {
    if (_formKey.currentState!.validate()) {
      final members = [
        authService.currentUser!.uid,
        ..._selectedMembers.map((u) => u.uid),
      ];

      final channel = ChannelModel(
        id: chatService.generateChannelId(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        members: members,
        createdBy: authService.currentUser!.uid,
        createdAt: DateTime.now(),
        isPrivate: _isPrivate,
      );

      await chatService.createChannel(channel);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}