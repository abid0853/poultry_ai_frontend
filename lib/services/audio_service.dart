import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioService {
  // V5 uses 'AudioRecorder', not 'Record'
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _currentPath;

  // 1. Check Permission
  Future<bool> hasPermission() async {
    // We can use the separate permission_handler package for better control
    var status = await Permission.microphone.request();
    return status.isGranted;
  }

  // 2. Start Recording
  Future<void> startRecording() async {
    bool permission = await hasPermission();
    
    if (permission) {
      final dir = await getApplicationDocumentsDirectory();
      _currentPath = '${dir.path}/scan_${DateTime.now().millisecondsSinceEpoch}.m4a';

      // V5 Syntax: Start requires a 'RecordConfig'
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc), 
        path: _currentPath!
      );
      print("Recording started at: $_currentPath");
    } else {
      print("Permission denied");
    }
  }

  // 3. Stop Recording
  Future<String?> stopRecording() async {
    final path = await _audioRecorder.stop();
    print("Recording stopped. Saved to: $path");
    return path;
  }
  
  // 4. Cleanup
  void dispose() {
    _audioRecorder.dispose();
  }
}