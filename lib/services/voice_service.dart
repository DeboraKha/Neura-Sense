import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

enum RecordingState {
  idle,
  recording,
  paused,
  processing
}

enum VoiceCommand {
  startVisit,
  pauseRecording,
  resumeRecording,
  endVisit,
  addNote,
  unknown
}

class VoiceService extends ChangeNotifier {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final SpeechToText _speechToText = SpeechToText();
  
  RecordingState _state = RecordingState.idle;
  String _currentTranscript = '';
  String _sessionId = '';
  DateTime? _sessionStartTime;
  int _sessionDuration = 0;
  bool _isListeningForCommands = false;
  
  RecordingState get state => _state;
  String get currentTranscript => _currentTranscript;
  String get sessionId => _sessionId;
  int get sessionDuration => _sessionDuration;
  bool get isRecording => _state == RecordingState.recording;
  bool get isPaused => _state == RecordingState.paused;
  bool get isListeningForCommands => _isListeningForCommands;

  VoiceService() {
    _initializeSpeechRecognition();
  }

  Future<void> _initializeSpeechRecognition() async {
    try {
      await _speechToText.initialize(
        onStatus: (status) => debugPrint('Speech status: $status'),
        onError: (error) => debugPrint('Speech error: $error'),
      );
    } catch (e) {
      debugPrint('Failed to initialize speech: $e');
    }
  }

  Future<bool> requestPermissions() async {
    final micStatus = await Permission.microphone.request();
    return micStatus.isGranted;
  }

  Future<void> startCommandListening() async {
    if (!_speechToText.isAvailable) {
      await _initializeSpeechRecognition();
    }

    if (_speechToText.isAvailable && !_isListeningForCommands) {
      _isListeningForCommands = true;
      
      await _speechToText.listen(
        onResult: (result) {
          _handleVoiceCommand(result.recognizedWords);
        },
        listenMode: ListenMode.dictation,
        cancelOnError: false,
        partialResults: true,
      );
      
      notifyListeners();
    }
  }

  Future<void> stopCommandListening() async {
    if (_isListeningForCommands) {
      await _speechToText.stop();
      _isListeningForCommands = false;
      notifyListeners();
    }
  }

  VoiceCommand _parseCommand(String text) {
    final lowerText = text.toLowerCase();
    
    if (lowerText.contains('start visit') || lowerText.contains('begin visit')) {
      return VoiceCommand.startVisit;
    } else if (lowerText.contains('pause recording') || lowerText.contains('pause')) {
      return VoiceCommand.pauseRecording;
    } else if (lowerText.contains('resume recording') || lowerText.contains('resume')) {
      return VoiceCommand.resumeRecording;
    } else if (lowerText.contains('end visit') || lowerText.contains('stop visit')) {
      return VoiceCommand.endVisit;
    } else if (lowerText.startsWith('add note') || lowerText.startsWith('note:')) {
      return VoiceCommand.addNote;
    }
    
    return VoiceCommand.unknown;
  }

  void _handleVoiceCommand(String command) {
    final parsedCommand = _parseCommand(command);
    
    switch (parsedCommand) {
      case VoiceCommand.startVisit:
        startRecording();
        break;
      case VoiceCommand.pauseRecording:
        pauseRecording();
        break;
      case VoiceCommand.resumeRecording:
        resumeRecording();
        break;
      case VoiceCommand.endVisit:
        stopRecording();
        break;
      case VoiceCommand.addNote:
        _addQuickNote(command);
        break;
      case VoiceCommand.unknown:
        break;
    }
  }

  Future<void> startRecording() async {
    if (_state != RecordingState.idle && _state != RecordingState.paused) {
      return;
    }

    final hasPermission = await requestPermissions();
    if (!hasPermission) {
      debugPrint('Microphone permission denied');
      return;
    }

    try {
      _sessionId = DateTime.now().millisecondsSinceEpoch.toString();
      _sessionStartTime = DateTime.now();
      _currentTranscript = '';
      
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: '/tmp/visit_$_sessionId.m4a',
      );

      if (_speechToText.isAvailable) {
        await _speechToText.listen(
          onResult: (result) {
            _currentTranscript = result.recognizedWords;
            notifyListeners();
          },
          listenMode: ListenMode.dictation,
          cancelOnError: false,
          partialResults: true,
        );
      }

      _state = RecordingState.recording;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to start recording: $e');
    }
  }

  Future<void> pauseRecording() async {
    if (_state != RecordingState.recording) return;

    try {
      await _audioRecorder.pause();
      await _speechToText.stop();
      
      _state = RecordingState.paused;
      _updateSessionDuration();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to pause recording: $e');
    }
  }

  Future<void> resumeRecording() async {
    if (_state != RecordingState.paused) return;

    try {
      await _audioRecorder.resume();
      
      if (_speechToText.isAvailable) {
        await _speechToText.listen(
          onResult: (result) {
            _currentTranscript += ' ${result.recognizedWords}';
            notifyListeners();
          },
          listenMode: ListenMode.dictation,
          cancelOnError: false,
          partialResults: true,
        );
      }

      _state = RecordingState.recording;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to resume recording: $e');
    }
  }

  Future<String?> stopRecording() async {
    if (_state == RecordingState.idle) return null;

    try {
      _state = RecordingState.processing;
      notifyListeners();

      final path = await _audioRecorder.stop();
      await _speechToText.stop();
      
      _updateSessionDuration();
      
      final transcript = _currentTranscript;
      
      _state = RecordingState.idle;
      _currentTranscript = '';
      _sessionStartTime = null;
      
      notifyListeners();
      
      return transcript;
    } catch (e) {
      debugPrint('Failed to stop recording: $e');
      _state = RecordingState.idle;
      notifyListeners();
      return null;
    }
  }

  void _addQuickNote(String noteText) {
    final noteContent = noteText
        .replaceFirst(RegExp(r'add note:?', caseSensitive: false), '')
        .replaceFirst(RegExp(r'note:?', caseSensitive: false), '')
        .trim();
    
    if (noteContent.isNotEmpty) {
      _currentTranscript += '\n[QUICK NOTE: $noteContent]';
      notifyListeners();
    }
  }

  void _updateSessionDuration() {
    if (_sessionStartTime != null) {
      _sessionDuration = DateTime.now().difference(_sessionStartTime!).inMinutes;
    }
  }

  String getFormattedDuration() {
    final hours = _sessionDuration ~/ 60;
    final minutes = _sessionDuration % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _speechToText.stop();
    super.dispose();
  }
}