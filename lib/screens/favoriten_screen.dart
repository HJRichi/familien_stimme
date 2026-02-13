import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'kontakte_screen.dart';
import 'chat_screen.dart';
import 'record_screen.dart';
import '../widgets/umschalt_button.dart';
import '../models/kontakt_model.dart';
import '../services/favoriten_service.dart';

class FavoritenScreen extends StatefulWidget {
  final KontaktModel? initialSelectedContact;

  const FavoritenScreen({
    super.key,
    this.initialSelectedContact,
  });

  @override
  State<FavoritenScreen> createState() => _FavoritenScreenState();
}

class _FavoritenScreenState extends State<FavoritenScreen> {
  List<KontaktModel> _favoriten = [];
  bool _isLoading = true;
  KontaktModel? _selectedContact;
  String _appVersion = 'Lädt...'; // NEU für Version

  @override
  void initState() {
    super.initState();
    _selectedContact = widget.initialSelectedContact;
    _ladeVersion(); // NEU!
    _ladeFavoriten();
  }

  // NEU: Version automatisch laden
  Future<void> _ladeVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = 'Version ${info.version}+${info.buildNumber}';
      });
    } catch (e) {
      setState(() {
        _appVersion = 'Version unbekannt';
      });
    }
  }

  Future<void> _ladeFavoriten() async {
    setState(() => _isLoading = true);
    final favoriten = await FavoritenService.ladeFavoriten();
    
    if (widget.initialSelectedContact != null &&
        favoriten.any((k) => k.id == widget.initialSelectedContact!.id)) {
      _selectedContact = widget.initialSelectedContact;
    } else if (_selectedContact == null && favoriten.isNotEmpty) {
      _selectedContact = favoriten[0];
    }
    
    setState(() {
      _favoriten = favoriten;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorit(KontaktModel kontakt) async {
    // Prüfen ob der zu löschende Kontakt der aktuell ausgewählte ist
    final istAusgewaehlt = _selectedContact?.id == kontakt.id;
    
    await FavoritenService.toggleFavorit(kontakt);
    await _ladeFavoriten();
    
    // Wenn der ausgewählte Kontakt entfernt wurde, Selektion zurücksetzen
    if (istAusgewaehlt) {
      setState(() {
        _selectedContact = _favoriten.isNotEmpty ? _favoriten[0] : null;
      });
    }
  }

  void _selectContact(KontaktModel kontakt) {
    setState(() {
      _selectedContact = kontakt;
    });
  }

  void _navigateToChat() {
    if (_selectedContact != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(
            kontakt: _selectedContact!,
            onBackToFavorites: (returnedContact) {
              if (returnedContact != null) {
                setState(() {
                  _selectedContact = returnedContact;
                });
              }
            },
          ),
        ),
      );
    } else {
      _showSelectFirstSnackbar();
    }
  }

  void _navigateToRecord() {
    if (_selectedContact != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecordScreen(
            kontakt: _selectedContact!,
            onBackToFavorites: (returnedContact) {
              if (returnedContact != null) {
                setState(() {
                  _selectedContact = returnedContact;
                });
              }
            },
          ),
        ),
      );
    } else {
      _showSelectFirstSnackbar();
    }
  }

  // Doppelklick auf Favorit öffnet direkt Record
  void _onDoubleClick(KontaktModel kontakt) {
    setState(() {
      _selectedContact = kontakt;
    });
    _navigateToRecord();
  }

  Future<void> _navigateToKontakte() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const KontakteScreen(),
      ),
    );
    await _ladeFavoriten();
  }

  void _showSelectFirstSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bitte wähle zuerst einen Favoriten aus'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Familien Stimme - Favoriten'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _ladeFavoriten,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: UmschaltButton(
              isFavoritenAnsicht: true,
              onPressed: _navigateToKontakte,
            ),
          ),
          const Divider(height: 1, thickness: 1),
          
          Expanded(child: _buildFavoritenListe()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mic),
            label: 'Record',
          ),
        ],
        onTap: (index) {
          if (index == 0) _navigateToChat();
          if (index == 1) _navigateToRecord();
        },
      ),
    );
  }

  Widget _buildFavoritenListe() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_favoriten.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.family_restroom, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 20),
            Text(
              'Noch keine Favoriten',
              style: TextStyle(fontSize: 22, color: Colors.grey[600]),
            ),
            const SizedBox(height: 10),
            Text(
              'Tippe auf "Zu Alle Kontakte wechseln" oben,\num Familienmitglieder als Favoriten zu markieren',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            ),
            const SizedBox(height: 40),
            // Versionsnummer AUTOMATISCH!
            Text(
              _appVersion, // Dynamisch aus pubspec.yaml!
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _favoriten.length,
      itemBuilder: (context, index) {
        final kontakt = _favoriten[index];
        final isSelected = _selectedContact?.id == kontakt.id;
        
        return GestureDetector(
          onTap: () {
            _selectContact(kontakt);
          },
          onDoubleTap: () {
            _onDoubleClick(kontakt);
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            color: isSelected ? Colors.blue[50] : null,
            elevation: isSelected ? 3 : 1,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isSelected ? Colors.green : Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                child: Text(kontakt.name.isNotEmpty ? kontakt.name[0].toUpperCase() : '?'),
              ),
              title: Text(
                kontakt.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.green[800] : Colors.black,
                ),
              ),
              subtitle: kontakt.telefon != null 
                ? Text(
                    kontakt.telefon!,
                    style: TextStyle(color: isSelected ? Colors.green[600] : Colors.grey),
                  ) 
                : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected)
                    Icon(
                      Icons.check_circle,
                      color: Colors.green[700],
                      size: 28,
                    ),
                  if (isSelected) const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      Icons.favorite,
                      color: isSelected ? Colors.red[700] : Colors.red,
                    ),
                    onPressed: () => _toggleFavorit(kontakt),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}