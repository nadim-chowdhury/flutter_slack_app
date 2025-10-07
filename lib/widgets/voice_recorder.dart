import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class VoiceRecorderDialog extends StatefulWidget {
  const VoiceRecorderDialog({Key? key}) : super(key: key);

  @override
  State<VoiceRecorderDialog> createState() => _VoiceRecorderDialogState();
}

class _VoiceRecorderDialogState extends State<VoiceRecorderDialog> {
  FlutterSoundRecorder? _recorder;
  bool _isRecording = false;
  Duration _recordDuration = Duration.zero;
  String? _recordPath;

  @override
  void initState() {
    super.initState();
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      Navigator.pop(context);
      return;
    }

    _recorder = FlutterSoundRecorder();
    await _recorder!.openRecorder();
    
    final directory = await getTemporaryDirectory();
    _recordPath = '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.aac';
    
    _startRecording();
  }

  Future<void> _startRecording() async {
    await _recorder!.startRecorder(
      toFile: _recordPath,
      codec: Codec.aacADTS,
    );

    setState(() => _isRecording = true);

    _recorder!.onProgress!.listen((e) {
      setState(() => _recordDuration = e.duration);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Recording Voice Message'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mic,
            size: 80,
            color: _isRecording ? Colors.red : Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            '${_recordDuration.inMinutes}:${(_recordDuration.inSeconds % 60).toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (_isRecording)
            const Text('Recording...', style: TextStyle(color: Colors.red)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await _recorder?.stopRecorder();
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            await _recorder?.stopRecorder();
            if (_recordPath != null) {
              Navigator.pop(context, File(_recordPath!));
            }
          },
          child: const Text('Send'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _recorder?.closeRecorder();
    super.dispose();
  }
}