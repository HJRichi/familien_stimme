import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Transcription Service - Whisper Server
///
/// Dein eigener Whisper Server auf Hetzner!
/// Server: http://91.99.78.38:8000
///
/// SPÄTER einfach änderbar:
/// - Model: base -> small -> medium
/// - Server: Hetzner -> anderer Server
class TranscriptionService {
  // KONFIGURATION - Hier kannst du alles anpassen!
  static const String _serverUrl = 'http://91.99.78.38:8000';
  static const String _model = 'small'; // tiny, base, small, medium
  static const String _language = 'de'; // Deutsch

  bool _initialized = true; // Immer bereit!

  /// Service initialisieren (macht nichts, da Server schon läuft)
  Future<void> initialize() async {
    print('✅ Whisper Server: $_serverUrl');
    print('✅ Model: $_model');
    print('✅ Sprache: $_language');
  }

  /// Transkribiere Audio-Datei
  ///
  /// Sendet Audio an deinen Whisper Server und bekommt Text zurück!
  Future<String> transcribeAudioFile(String audioPath) async {
    try {
      print('🎤 Transkription gestartet: $audioPath');

      // Audio-Datei prüfen
      final audioFile = File(audioPath);
      if (!await audioFile.exists()) {
        print('❌ Audio-Datei nicht gefunden: $audioPath');
        return _generateFallbackText();
      }

      final fileSize = await audioFile.length();
      print('📦 Audio-Datei: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB');

      // HTTP Multipart Request erstellen
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_serverUrl/v1/audio/transcriptions'),
      );

      // Audio-Datei anhängen
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        audioPath,
      ));

      // Parameter setzen
      request.fields['model'] = _model;
      request.fields['language'] = _language;

      print('☁️ Sende an Whisper Server...');

      // Request senden (mit Timeout)
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 120), // 2 Minuten Timeout (für lange Audios)
        onTimeout: () {
          throw Exception('Timeout: Server antwortet nicht');
        },
      );

      // Response lesen
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // Erfolgreich!
        final jsonResponse = json.decode(response.body);
        final transcription = jsonResponse['text'] as String;

        print('✅ Transkription erfolgreich: ${transcription.substring(0, transcription.length > 50 ? 50 : transcription.length)}...');

        return transcription.trim();
      } else {
        // Fehler vom Server
        print('❌ Server Fehler ${response.statusCode}: ${response.body}');
        return _generateFallbackText();
      }

    } on SocketException catch (e) {
      // Keine Internet-Verbindung
      print('❌ Keine Verbindung zum Server: $e');
      return _generateFallbackText(offline: true);
    } catch (e) {
      // Anderer Fehler
      print('❌ Fehler bei Transkription: $e');
      return _generateFallbackText();
    }
  }

  /// Fallback-Text wenn Transkription fehlschlägt
  String _generateFallbackText({bool offline = false}) {
    final timestamp = DateTime.now();

    if (offline) {
      return 'Sprachnachricht (offline) vom ${timestamp.day}.${timestamp.month}.${timestamp.year} '
          'um ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')} Uhr';
    }

    return 'Sprachnachricht vom ${timestamp.day}.${timestamp.month}.${timestamp.year} '
        'um ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')} Uhr';
  }

  /// Service aufräumen (nichts zu tun)
  void dispose() {
    print('🗑️ Transcription Service disposed');
  }
}