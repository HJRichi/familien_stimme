import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'record_screen.dart';
import '../models/kontakt_model.dart';
import '../models/nachricht_model.dart';
import '../services/audio_service.dart';
import '../services/nachrichten_service.dart';

class ChatScreen extends StatefulWidget {
  final KontaktModel kontakt;
  final Function(KontaktModel?)? onBackToFavorites;

  const ChatScreen({
    super.key,
    required this.kontakt,
    this.onBackToFavorites,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final AudioService _audioService = AudioService();
  List<NachrichtModel> _nachrichten = [];
  NachrichtModel? _selectedNachricht;
  NachrichtModel? _pendingNachricht;
  bool _isPlaying = false;
  int _currentPlayingIndex = -1;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ladeNachrichten();
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }

  Future<void> _ladeNachrichten() async {
    setState(() => _isLoading = true);

    final nachrichten = await NachrichtenService.ladeNachrichten(widget.kontakt.id);

    final pending = nachrichten.where((n) => !n.istVersendet).toList();
    final versendete = nachrichten.where((n) => n.istVersendet).toList();

    setState(() {
      _nachrichten = versendete;
      _pendingNachricht = pending.isNotEmpty ? pending.last : null;

      if (_pendingNachricht == null && _nachrichten.isNotEmpty) {
        _selectedNachricht = _nachrichten.last;
      }

      _isLoading = false;
    });
  }

  void _navigateToFavorites() {
    if (widget.onBackToFavorites != null) {
      widget.onBackToFavorites!(widget.kontakt);
    }
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _navigateToRecord({String? kontextText}) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => RecordScreen(
          kontakt: widget.kontakt,
          kontextText: kontextText,
          onBackToFavorites: widget.onBackToFavorites,
        ),
      ),
    );
  }

  Future<void> _togglePlayStop() async {
    if (_isPlaying) {
      await _audioService.stopAudio();
      setState(() {
        _isPlaying = false;
        _currentPlayingIndex = -1;
      });
    } else {
      if (_selectedNachricht != null) {
        final startIndex = _nachrichten.indexOf(_selectedNachricht!);
        await _playFromIndex(startIndex);
      }
    }
  }

  Future<void> _playFromIndex(int startIndex) async {
    setState(() => _isPlaying = true);

    for (int i = startIndex; i < _nachrichten.length; i++) {
      if (!_isPlaying) break;

      setState(() => _currentPlayingIndex = i);

      final nachricht = _nachrichten[i];
      await _audioService.playAudio(nachricht.audioPfad);

      await for (final state in _audioService.playerStateStream) {
        if (state == AudioPlayState.completed || state == AudioPlayState.stopped) {
          break;
        }
      }

      await Future.delayed(const Duration(milliseconds: 500));
    }

    setState(() {
      _isPlaying = false;
      _currentPlayingIndex = -1;
    });
  }

  void _selectNachricht(NachrichtModel nachricht) {
    setState(() {
      _selectedNachricht = nachricht;
      _isPlaying = false;
      _currentPlayingIndex = -1;
    });
    _audioService.stopAudio();
  }

  void _onNachrichtDoppelklick(NachrichtModel nachricht) {
    _navigateToRecord(kontextText: nachricht.textInhalt);
  }

  Future<void> _pendingNachrichtLoeschen() async {
    if (_pendingNachricht != null) {
      await NachrichtenService.loescheNachricht(_pendingNachricht!.id);
      await _ladeNachrichten();
    }
  }

  Future<void> _pendingNachrichtNeuAufnehmen() async {
    await _pendingNachrichtLoeschen();
    _navigateToRecord();
  }

  Future<void> _pendingNachrichtSenden() async {
    if (_pendingNachricht != null) {
      final versendet = _pendingNachricht!.copyWith(istVersendet: true);
      await NachrichtenService.aktualisierenNachricht(versendet);
      await _ladeNachrichten();
    }
  }

  String _formatDatum(DateTime datum) {
    final weekday = DateFormat('EEEE', 'de_DE').format(datum);
    final date = DateFormat('dd.MM.yyyy').format(datum);
    return '${weekday[0].toUpperCase()}${weekday.substring(1)}, $date';
  }

  // NEU: Test-Nachrichten erstellen
  Future<void> _erstelleTestNachrichten() async {
    // ERST ALLE ALTEN LÖSCHEN!
    await NachrichtenService.loescheAlleNachrichten();
    print('✅ Alte Nachrichten gelöscht');

    final now = DateTime.now();

    final testNachrichten = [
      // Vor 3 Tagen
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_1',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: false, // Empfangen
        audioPfad: '/test/audio1.m4a',
        textInhalt: 'Hallo! Wie geht es dir? Ich hoffe es geht dir gut!',
        zeitstempel: now.subtract(const Duration(days: 3, hours: 10)),
        istVersendet: true,
      ),
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_2',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: true, // Von mir
        audioPfad: '/test/audio2.m4a',
        textInhalt: 'Mir geht es super, danke der Nachfrage! Und dir?',
        zeitstempel: now.subtract(const Duration(days: 3, hours: 9)),
        istVersendet: true,
      ),
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_3',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: false,
        audioPfad: '/test/audio3.m4a',
        textInhalt: 'Auch gut! Sollen wir uns bald mal treffen?',
        zeitstempel: now.subtract(const Duration(days: 3, hours: 8)),
        istVersendet: true,
      ),

      // Vor 1 Tag
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_4',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: true,
        audioPfad: '/test/audio4.m4a',
        textInhalt: 'Ja gerne! Wie wäre es am Wochenende?',
        zeitstempel: now.subtract(const Duration(days: 1, hours: 14)),
        istVersendet: true,
      ),
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_5',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: false,
        audioPfad: '/test/audio5.m4a',
        textInhalt: 'Perfekt! Samstag um 14 Uhr?',
        zeitstempel: now.subtract(const Duration(days: 1, hours: 13)),
        istVersendet: true,
      ),
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_6',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: true,
        audioPfad: '/test/audio6.m4a',
        textInhalt: 'Super, passt! Freue mich schon! 😊',
        zeitstempel: now.subtract(const Duration(days: 1, hours: 12)),
        istVersendet: true,
      ),

      // Heute
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_7',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: false,
        audioPfad: '/test/audio7.m4a',
        textInhalt: 'Wo wollen wir uns treffen?',
        zeitstempel: now.subtract(const Duration(hours: 2)),
        istVersendet: true,
      ),
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_8',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: true,
        audioPfad: '/test/audio8.m4a',
        textInhalt: 'Wie wäre es im Café in der Stadtmitte?',
        zeitstempel: now.subtract(const Duration(hours: 1, minutes: 30)),
        istVersendet: true,
      ),
      NachrichtModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}_9',
        kontaktId: widget.kontakt.id,
        kontaktName: widget.kontakt.name,
        istGesendet: false,
        audioPfad: '/test/audio9.m4a',
        textInhalt: 'Gute Idee! Bis dann!',
        zeitstempel: now.subtract(const Duration(hours: 1)),
        istVersendet: true,
      ),
    ];

    print('📝 Erstelle ${testNachrichten.length} Test-Nachrichten für Kontakt: ${widget.kontakt.id}');

    // Alle Test-Nachrichten speichern
    for (var nachricht in testNachrichten) {
      await NachrichtenService.speichereNachricht(nachricht);
      print('  ✓ Gespeichert: ${nachricht.id}');
    }

    print('🔄 Lade Nachrichten neu...');

    // Neu laden
    await _ladeNachrichten();

    print('📊 Geladene Nachrichten: ${_nachrichten.length}');

    // Feedback
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ ${testNachrichten.length} Test-Nachrichten erstellt! (${_nachrichten.length} geladen)'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPending = _pendingNachricht != null;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                widget.kontakt.name.isNotEmpty
                    ? widget.kontakt.name[0].toUpperCase()
                    : '?',
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.kontakt.name,
                    style: const TextStyle(fontSize: 18),
                  ),
                  if (widget.kontakt.telefon != null)
                    Text(
                      widget.kontakt.telefon!,
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        automaticallyImplyLeading: false,
        // DEBUG-Button für Test-Nachrichten
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Test-Nachrichten erstellen',
            onPressed: _erstelleTestNachrichten,
          ),
        ],
      ),
      body: Column(
        children: [
          // Nachrichten-Liste
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildChatListe(),
          ),

          // Pending-Nachricht Buttons (VOR Bottom-Bar!)
          if (hasPending) _buildPendingButtons(),

          // FESTE Bottom-Bar
          _buildBottomBar(hasPending),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool hasPending) {
    return SafeArea(
      bottom: true,
      top: false, // Nur unten schützen
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // LINKS: Favoriten
            _buildNavButton(
              icon: Icons.star,
              label: 'Favoriten',
              isVisible: true,
              isEnabled: !hasPending,
              onPressed: _navigateToFavorites,
            ),

            // MITTE: Play/Stop (nur ohne pending sichtbar)
            _buildNavButton(
              icon: _isPlaying ? Icons.stop : Icons.play_arrow,
              label: _isPlaying ? 'Stop' : 'Play',
              isVisible: !hasPending,
              isEnabled: !hasPending,
              onPressed: _togglePlayStop,
            ),

            // RECHTS: Record
            _buildNavButton(
              icon: Icons.mic,
              label: 'Record',
              isVisible: true,
              isEnabled: !hasPending,
              onPressed: _navigateToRecord,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required bool isVisible,
    required bool isEnabled,
    required VoidCallback onPressed,
  }) {
    if (!isVisible) {
      return const SizedBox(width: 80);
    }

    return InkWell(
      onTap: isEnabled ? onPressed : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 2), // Noch kleiner: 2
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22, // Noch kleiner: 22
              color: isEnabled ? Colors.blue : Colors.grey[300],
            ),
            const SizedBox(height: 1), // Noch kleiner: 1
            Text(
              label,
              style: TextStyle(
                fontSize: 10, // Noch kleiner: 10
                color: isEnabled ? Colors.blue : Colors.grey[300],
                fontWeight: isEnabled ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatListe() {
    if (_nachrichten.isEmpty && _pendingNachricht == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 20),
            Text(
              'Noch keine Nachrichten',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
            const SizedBox(height: 10),
            Text(
              'Tippe unten auf "Record"\num die erste Nachricht aufzunehmen',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _nachrichten.length + (_pendingNachricht != null ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _nachrichten.length) {
            return _buildPendingNachrichtBubble();
          }

          final nachricht = _nachrichten[index];
          final showDatum = index == 0 ||
              !_isSameDay(_nachrichten[index - 1].zeitstempel, nachricht.zeitstempel);

          return Column(
            children: [
              if (showDatum) _buildDatumHeader(nachricht.zeitstempel),
              _buildNachrichtBubble(nachricht, index),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDatumHeader(DateTime datum) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          _formatDatum(datum),
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildNachrichtBubble(NachrichtModel nachricht, int index) {
    final isSelected = _selectedNachricht?.id == nachricht.id;
    final isPlaying = _currentPlayingIndex == index;
    final istVonMir = nachricht.istGesendet;

    return GestureDetector(
      onTap: () => _selectNachricht(nachricht),
      onDoubleTap: () => _onNachrichtDoppelklick(nachricht),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Align(
          alignment: istVonMir ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            decoration: BoxDecoration(
              color: istVonMir
                  ? (isSelected ? Colors.green[200] : Colors.green[100])
                  : (isSelected ? Colors.white : Colors.grey[100]),
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: Colors.green, width: 2)
                  : null,
              boxShadow: [
                if (isPlaying)
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isPlaying)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up, size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        'Spielt ab...',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                if (isPlaying) const SizedBox(height: 4),

                Text(
                  nachricht.textInhalt,
                  style: const TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 4),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      DateFormat('HH:mm').format(nachricht.zeitstempel),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Colors.green[700],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPendingNachrichtBubble() {
    if (_pendingNachricht == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.orange[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange, width: 2),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: Colors.orange[800], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Noch nicht gesendet',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _pendingNachricht!.textInhalt,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildPendingButton(
            icon: Icons.delete,
            label: 'Löschen',
            color: Colors.red,
            onPressed: _pendingNachrichtLoeschen,
          ),
          _buildPendingButton(
            icon: Icons.mic,
            label: 'Neu',
            color: Colors.orange,
            onPressed: _pendingNachrichtNeuAufnehmen,
          ),
          _buildPendingButton(
            icon: Icons.send,
            label: 'Senden',
            color: Colors.green,
            onPressed: _pendingNachrichtSenden,
          ),
        ],
      ),
    );
  }

  Widget _buildPendingButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 16),
          label: Text(label, style: const TextStyle(fontSize: 10)),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            minimumSize: const Size(0, 36),
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}