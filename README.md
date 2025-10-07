# flutter_slack_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# 🚀 Flutter Chat App Pro - Complete Slack/Discord Clone

A fully-featured, production-ready chat application built with Flutter and Firebase. This app includes all the modern features you'd expect from a professional chat platform.

## ✨ Features

### Core Features

- ✅ **User Authentication** - Email/Password sign up and login
- ✅ **Channel Management** - Create public and private channels
- ✅ **Real-time Messaging** - Instant message delivery with Firebase
- ✅ **Rich Media Support** - Send images, files, and voice messages
- ✅ **Message Reactions** - React to messages with emojis
- ✅ **Message Threading** - Reply to messages in threads
- ✅ **Message Editing & Deletion** - Edit and delete your own messages
- ✅ **Message Pinning** - Pin important messages to channels
- ✅ **Typing Indicators** - See when others are typing
- ✅ **User Presence** - Online/offline status and last seen
- ✅ **User Profiles** - Customizable profiles with photos and status messages
- ✅ **@Mentions** - Mention users in messages
- ✅ **Search** - Search messages and users
- ✅ **File Uploads** - Share documents and files
- ✅ **Voice Messages** - Record and send voice messages
- ✅ **Emoji Picker** - Full emoji support in messages

### Advanced Features

- 🎨 **Dark Theme** - Beautiful dark mode UI
- 📱 **Responsive Design** - Works on all screen sizes
- 🔔 **Unread Counts** - Track unread messages per channel
- 👥 **Member Management** - View and manage channel members
- 🔒 **Private Channels** - Invite-only channels
- 📍 **Channel Settings** - Customize channel properties
- 🎯 **Message Replies** - Reply to specific messages
- 📌 **Pinned Messages View** - Dedicated screen for pinned messages
- ⏰ **Timestamp Formatting** - Smart timestamp display
- 🖼️ **Image Caching** - Efficient image loading with caching
- 🎤 **Audio Player** - Built-in audio message player

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- Flutter SDK (3.0.0 or higher)
- Dart SDK (2.17.0 or higher)
- Android Studio or VS Code with Flutter extensions
- Firebase CLI
- Node.js (for Firebase tools)

## 🛠️ Installation & Setup

### Step 1: Clone and Install Dependencies

```bash
# Create a new Flutter project
flutter create chat_app_pro
cd chat_app_pro

# Copy all the provided code files into your project structure:
# - lib/main.dart
# - lib/models/
# - lib/services/
# - lib/screens/
# - lib/widgets/
```

### Step 2: Update pubspec.yaml

Add the following dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  firebase_storage: ^11.5.6

  # State Management
  provider: ^6.1.1

  # UI Components
  cached_network_image: ^3.3.0
  emoji_picker_flutter: ^1.6.3

  # File Handling
  image_picker: ^1.0.5
  file_picker: ^6.1.1
  path_provider: ^2.1.1

  # Audio
  flutter_sound: ^9.2.13
  permission_handler: ^11.1.0

  # Utilities
  intl: ^0.18.1
  uuid: ^4.2.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.0
```

Then run:

```bash
flutter pub get
```

### Step 3: Firebase Setup

#### 3.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Follow the setup wizard
4. Enable Google Analytics (optional)

#### 3.2 Install Firebase CLI Tools

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

#### 3.3 Configure Firebase for Flutter

```bash
# Login to Firebase
firebase login

# Configure your Flutter app
flutterfire configure
```

This will:

- Create a `firebase_options.dart` file
- Register your app with Firebase
- Download configuration files

#### 3.4 Enable Firebase Authentication

1. In Firebase Console, go to **Authentication**
2. Click "Get Started"
3. Enable **Email/Password** sign-in method

#### 3.5 Set Up Firestore Database

1. Go to **Firestore Database**
2. Click "Create Database"
3. Start in **Production Mode**
4. Choose a location
5. Replace the default rules with these:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // User documents
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    // Channel documents
    match /channels/{channelId} {
      allow read: if request.auth != null &&
                   request.auth.uid in resource.data.members;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null &&
                              request.auth.uid == resource.data.createdBy;
    }

    // Message documents
    match /messages/{messageId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null &&
                              request.auth.uid == resource.data.senderId;
    }

    // Typing indicators
    match /typing/{typingId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

#### 3.6 Set Up Firebase Storage

1. Go to **Storage**
2. Click "Get Started"
3. Start in **Production Mode**
4. Replace the default rules with these:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
                    request.resource.size < 10 * 1024 * 1024; // 10MB limit
    }
  }
}
```

### Step 4: Platform-Specific Configuration

#### Android Setup

1. Open `android/app/build.gradle`
2. Set minimum SDK version:

```gradle
defaultConfig {
    minSdkVersion 21  // Change from 16 to 21
    targetSdkVersion 33
}
```

3. Add permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
```

#### iOS Setup

1. Open `ios/Runner/Info.plist`
2. Add the following keys:

```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to take photos</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs photo library access to select images</string>
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access to record voice messages</string>
```

### Step 5: Project Structure

Organize your project files like this:

```
lib/
├── main.dart
├── models/
│   ├── user_model.dart
│   ├── channel_model.dart
│   └── message_model.dart
├── services/
│   ├── auth_service.dart
│   ├── chat_service.dart
│   └── notification_service.dart
├── screens/
│   ├── auth_screen.dart
│   ├── home_screen.dart
│   ├── chat_screen.dart
│   ├── create_channel_screen.dart
│   ├── profile_screen.dart
│   ├── search_screen.dart
│   ├── channel_settings_screen.dart
│   ├── thread_screen.dart
│   └── pinned_messages_screen.dart
└── widgets/
    ├── message_bubble.dart
    ├── audio_player_widget.dart
    └── voice_recorder.dart
```

## 🚀 Running the App

### Development Mode

```bash
# Run on connected device/emulator
flutter run

# Run with hot reload
flutter run --hot

# Run on specific device
flutter devices
flutter run -d <device_id>
```

### Build for Production

#### Android

```bash
flutter build apk --release        # Build APK
flutter build appbundle --release  # Build App Bundle (recommended for Play Store)
```

#### iOS

```bash
flutter build ios --release
# Then open Xcode to archive and distribute
```

## 📱 Usage Guide

### For Users

1. **Sign Up**: Create an account with email and password
2. **Create Channel**: Tap the + button to create a new channel
3. **Send Messages**: Type and send text messages
4. **Add Media**: Tap + to send images, files, or voice messages
5. **React to Messages**: Long-press a message to add reactions
6. **Reply in Thread**: Tap "Reply in thread" to start a conversation
7. **Pin Messages**: Pin important messages for easy access
8. **Edit Profile**: Update your name, photo, and status

### For Developers

#### Adding New Features

**Example: Add Message Forwarding**

```dart
// In ChatService
Future<void> forwardMessage(MessageModel message, String targetChannelId) async {
  final forwardedMessage = MessageModel(
    id: generateMessageId(),
    channelId: targetChannelId,
    senderId: message.senderId,
    senderName: message.senderName,
    content: message.content,
    imageUrl: message.imageUrl,
    timestamp: DateTime.now(),
  );
  await sendMessage(forwardedMessage);
}
```

#### Customizing the UI

**Change Theme Colors**

```dart
// In main.dart
theme: ThemeData(
  primarySwatch: Colors.blue,  // Change this
  brightness: Brightness.dark,
  // ... other theme properties
),
```

## 🔧 Troubleshooting

### Common Issues

**1. Firebase not initialized**

```
Solution: Make sure Firebase.initializeApp() is called in main()
```

**2. Permission denied on Android**

```
Solution: Add permissions to AndroidManifest.xml and request at runtime
```

**3. Build fails on iOS**

```
Solution: Run 'pod install' in ios/ directory
cd ios && pod install && cd ..
```

**4. Audio recording doesn't work**

```
Solution: Grant microphone permissions in device settings
```

## 🎯 Future Enhancements

### Planned Features

- [ ] Video calling integration (Agora/WebRTC)
- [ ] Push notifications (FCM)
- [ ] Message read receipts
- [ ] Group video calls
- [ ] Screen sharing
- [ ] Custom emoji packs
- [ ] Message scheduling
- [ ] Bot integration
- [ ] End-to-end encryption
- [ ] Multi-device sync
- [ ] Desktop app (Windows, macOS, Linux)
- [ ] Web app support

### Performance Optimizations

- [ ] Message pagination
- [ ] Image compression
- [ ] Offline mode
- [ ] Background sync
- [ ] Memory optimization

## 📄 License

This project is provided as-is for educational and commercial use.

## 🤝 Contributing

Contributions are welcome! Feel free to:

- Report bugs
- Suggest new features
- Submit pull requests
- Improve documentation

## 📞 Support

For issues and questions:

- Create an issue on GitHub
- Check Firebase documentation
- Review Flutter documentation

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- All package authors used in this project

---

**Happy Coding! 🎉**

Built with ❤️ using Flutter and Firebase
