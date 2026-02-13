import 'dart:async';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';

/// Audio Service - NUR für Aufnahme & Wiedergabe
/// Transkription erfolgt separat über TranscriptionService!
class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool _isRecording = false;
  String? _currentRecordingPath;

  // Stream Controller für Player State
  final StreamController<AudioPlayState> _stateController =
  StreamController<AudioPlayState>.broadcast();

  // Subscription zum Canceln
  late final StreamSubscription _playerSubscription;

  AudioService() {
    // Lausche auf Player Events
    _playerSubscription = _player.onPlayerStateChanged.listen((state) {
      if (!_stateController.isClosed) {
        if (state == PlayerState.playing) {
          _stateController.add(AudioPlayState.playing);
        } else if (state == PlayerState.paused) {
          _stateController.add(AudioPlayState.paused);
        } else if (state == PlayerState.stopped) {
          _stateController.add(AudioPlayState.stopped);
        } else if (state == PlayerState.completed) {
          _stateController.add(AudioPlayState.completed);
        } else if (state == PlayerState.disposed) {
          _stateController.add(AudioPlayState.stopped);
        }
      }
    });
  }

  /// Audio aufnehmen starten
  Future<void> startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final fileName = 'aufnahme_${DateTime.now().millisecondsSinceEpoch}.m4a';
        _currentRecordingPath = '${tempDir.path}/$fileName';

        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: _currentRecordingPath!,
        );

        _isRecording = true;
        print('🎤 Audio: Aufnahme gestartet - $_currentRecordingPath');
      } else {
        throw Exception('Keine Audio-Permission');
      }
    } catch (e) {
      print('❌ Fehler beim Start der Aufnahme: $e');
      rethrow;
    }
  }

  /// Aufnahme stoppen - gibt Audio-Pfad zurück
  Future<String?> stopRecording() async {
    if (_isRecording) {
      try {
        final path = await _recorder.stop();
        _isRecording = false;
        print('⏹️ Audio: Aufnahme gestoppt - $path');
        return path;
      } catch (e) {
        print('❌ Fehler beim Stoppen der Aufnahme: $e');
        return null;
      }
    }
    return null;
  }

  /// Audio abspielen
  Future<void> playAudio(String filePath) async {
    try {
      await _player.stop();
      await _player.play(DeviceFileSource(filePath));
      print('▶️ Audio: Wiedergabe gestartet - $filePath');
    } catch (e) {
      print('❌ Fehler beim Abspielen: $e');
      rethrow;
    }
  }

  /// Audio stoppen
  Future<void> stopAudio() async {
    try {
      await _player.stop();
      print('⏹️ Audio: Wiedergabe gestoppt');
    } catch (e) {
      print('❌ Fehler beim Stoppen: $e');
    }
  }

  /// Player State Stream
  Stream<AudioPlayState> get playerStateStream => _stateController.stream;

  /// Prüfen ob gerade aufgenommen wird
  bool get isRecording => _isRecording;

  /// Aufnahme-Pfad
  String? get currentRecordingPath => _currentRecordingPath;

  /// Aufräumen
  void dispose() {
    _playerSubscription.cancel();
    _recorder.dispose();
    _player.dispose();
    _stateController.close();
    print('🗑️ Audio: Service disposed');
  }
}

/// PlayerState Enum
enum AudioPlayState {
  stopped,
  playing,
  paused,
  completed,
}