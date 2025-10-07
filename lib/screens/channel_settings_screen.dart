import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/chat_service.dart';
import '../models/channel_model.dart';

class ChannelSettingsScreen extends StatelessWidget {
  final ChannelModel channel;

  const ChannelSettingsScreen({Key? key, required this.channel})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Channel Settings'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Channel Info'),
            subtitle: Text(channel.description),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Members'),
            subtitle: Text('${channel.members.length} members'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to members list
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            trailing: Switch(
              value: true,
              onChanged: (val) {},
            ),
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: Text(channel.isPrivate ? 'Private Channel' : 'Public Channel'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text('Leave Channel', style: TextStyle(color: Colors.red)),
            onTap: () {
              // Leave channel logic
            },
          ),
        ],
      ),
    );
  }
}