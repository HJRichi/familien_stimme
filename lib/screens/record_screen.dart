import 'package:flutter/material.dart';
import 'chat_screen.dart';
import '../models/kontakt_model.dart';
import '../models/nachricht_model.dart';
import '../services/audio_service.dart';
import '../services/transcription_service.dart';
import '../services/nachrichten_service.dart';

class RecordScreen extends StatefulWidget {
  final KontaktModel kontakt;
  final String? kontextText; // Text aus Chat bei Doppelklick
  final Function(KontaktModel?)? onBackToFavorites;

  const RecordScreen({
    super.key,
    required this.kontakt,
    this.kontextText,
    this.onBackToFavorites,
  });

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> with SingleTickerProviderStateMixin {
  final AudioService _audioService = AudioService();
  final TranscriptionService _transcriptionService = TranscriptionService();
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Initialisiere Transcription Service
    _transcriptionService.initialize();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _audioService.dispose();
    _transcriptionService.dispose();
    super.dispose();
  }

  void _navigateToFavorites() {
    if (widget.onBackToFavorites != null) {
      widget.onBackToFavorites!(widget.kontakt);
    }
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _navigateToChat() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          kontakt: widget.kontakt,
          onBackToFavorites: widget.onBackToFavorites,
        ),
      ),
    );
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      // SCHRITT 1: Aufnahme stoppen
      _animationController.stop();
      _animationController.reset();

      final audioPath = await _audioService.stopRecording();

      if (audioPath != null && audioPath.isNotEmpty) {
        // SCHRITT 2: Nachricht mit Platzhalter-Text erstellen
        final nachricht = NachrichtModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          kontaktId: widget.kontakt.id,
          kontaktName: widget.kontakt.name,
          istGesendet: true, // von mir
          audioPfad: audioPath,
          textInhalt: '🔄 Transkribiere Text...', // Platzhalter!
          zeitstempel: DateTime.now(),
          istVersendet: false, // pending!
        );

        // SCHRITT 3: Speichern
        await NachrichtenService.speichereNachricht(nachricht);

        setState(() {
          _isRecording = false;
          _recordingDuration = Duration.zero;
        });

        // SCHRITT 4: SOFORT zu Chat wechseln
        _navigateToChat();

        // SCHRITT 5: Transkription im Hintergrund starten
        _startTranscriptionInBackground(audioPath, nachricht.id);
      } else {
        setState(() {
          _isRecording = false;
          _recordingDuration = Duration.zero;
        });
      }
    } else {
      // Aufnahme starten
      await _audioService.startRecording();
      _animationController.repeat(reverse: true);
      setState(() => _isRecording = true);

      // Timer starten für Anzeige
      _startTimer();
    }
  }

  void _startTimer() {
    Future.doWhile(() async {
      if (!_isRecording) return false;
      await Future.delayed(const Duration(seconds: 1));
      if (mounted && _isRecording) {
        setState(() {
          _recordingDuration += const Duration(seconds: 1);
        });
      }
      return _isRecording;
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  /// Transkription im Hintergrund starten (unabhängig vom UI)
  Future<void> _startTranscriptionInBackground(String audioPath, String nachrichtId) async {
    // Diese Methode läuft im Hintergrund, auch nachdem zu Chat gewechselt wurde
    try {
      print('📝 Starte Hintergrund-Transkription...');

      // Transkribiere Audio
      final transcribedText = await _transcriptionService.transcribeAudioFile(audioPath);

      print('✅ Transkription fertig: ${transcribedText.substring(0, transcribedText.length > 50 ? 50 : transcribedText.length)}...');

      // Lade alle Nachrichten
      final nachrichten = await NachrichtenService.ladeNachrichten(widget.kontakt.id);

      // Finde die Nachricht
      final nachricht = nachrichten.firstWhere(
            (n) => n.id == nachrichtId,
        orElse: () => throw Exception('Nachricht nicht gefunden'),
      );

      // Update mit echtem Text
      final updatedNachricht = nachricht.copyWith(
        textInhalt: transcribedText,
      );

      // Speichern
      await NachrichtenService.speichereNachricht(updatedNachricht);

      print('💾 Transkription gespeichert!');
    } catch (e) {
      print('❌ Fehler bei Hintergrund-Transkription: $e');

      // Fallback: Speichere Fehlermeldung
      try {
        final nachrichten = await NachrichtenService.ladeNachrichten(widget.kontakt.id);
        final nachricht = nachrichten.firstWhere((n) => n.id == nachrichtId);
        final updatedNachricht = nachricht.copyWith(
          textInhalt: 'Sprachnachricht (Transkription fehlgeschlagen)',
        );
        await NachrichtenService.speichereNachricht(updatedNachricht);
      } catch (e2) {
        print('❌ Konnte Fallback nicht speichern: $e2');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Aufnahme für ${widget.kontakt.name}'),
        backgroundColor: Theme.of(context).primaryColor,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // OBERER TEIL: Kontext-Text (wenn vorhanden)
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                color: Colors.grey[100],
                padding: const EdgeInsets.all(16),
                child: widget.kontextText != null
                    ? SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.reply, color: Colors.grey[600], size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Antwort auf:',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Text(
                          widget.kontextText!,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                )
                    : Center(
                  child: Text(
                    'Neue Nachricht an ${widget.kontakt.name}',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),

            const Divider(height: 1, thickness: 2),

            // UNTERER TEIL: Aufnahme-Controls
            Expanded(
              flex: 3,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar + Mikrofon ODER Animation während Aufnahme
                    if (!_isRecording)
                    // VOR Aufnahme: Avatar + Mikrofon nebeneinander
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.green,
                            child: Text(
                              widget.kontakt.name.isNotEmpty
                                  ? widget.kontakt.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(fontSize: 24, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.mic_none,
                            size: 60,
                            color: Colors.blue,
                          ),
                        ],
                      )
                    else
                    // WÄHREND Aufnahme: Animation
                      Column(
                        children: [
                          // Pulsierende rote Welle
                          AnimatedBuilder(
                            animation: _scaleAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scaleAnimation.value,
                                child: Icon(
                                  Icons.graphic_eq,
                                  size: 80,
                                  color: Colors.red,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'REC',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: 16),

                    // Timer (nur bei Aufnahme)
                    if (_isRecording)
                      Text(
                        _formatDuration(_recordingDuration),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Aufnahme-Button
                    ElevatedButton(
                      onPressed: _toggleRecording,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isRecording ? Colors.red : Colors.blue,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isRecording ? Icons.stop : Icons.fiber_manual_record,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _isRecording ? 'Aufnahme stoppen' : 'Aufnahme starten',
                            style: const TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Status-Text
                    Text(
                      _isRecording
                          ? 'Aufnahme läuft... Sprich jetzt'
                          : 'Bereit für Sprachnachricht',
                      style: TextStyle(
                        fontSize: 16,
                        color: _isRecording ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ), // SafeArea Ende
      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Favoriten',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
        ],
        onTap: (index) {
          if (index == 0) _navigateToFavorites();
          if (index == 1) _navigateToChat();
        },
      ),
    );
  }
}