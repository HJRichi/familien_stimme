import 'package:flutter/material.dart';
import '../models/kontakt_model.dart';
import '../services/favoriten_service.dart';
import '../services/kontakte_service.dart';  // NEU!
import '../widgets/umschalt_button.dart';

class KontakteScreen extends StatefulWidget {
  const KontakteScreen({super.key});

  @override
  State<KontakteScreen> createState() => _KontakteScreenState();
}

class _KontakteScreenState extends State<KontakteScreen> {
  List<KontaktModel> _kontakte = [];
  List<String> _favoritenIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ladeKontakte();
  }

  Future<void> _ladeKontakte() async {
    setState(() => _isLoading = true);
    /*
    // Mock-Kontakte laden
    await Future.delayed(const Duration(milliseconds: 500));
    final kontakte = MockKontakteService.getMockKontakte();
    */

    // Echte Kontakte vom Handy laden
    final kontakte = await KontakteService.ladeKontakte();
        
    // Favoriten-IDs laden
    final favoriten = await FavoritenService.ladeFavoriten();
    final favoritenIds = favoriten.map((k) => k.id).toList();
    
    setState(() {
      _kontakte = kontakte;
      _favoritenIds = favoritenIds;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorit(KontaktModel kontakt) async {
    await FavoritenService.toggleFavorit(kontakt);
    
    // Favoriten-Status sofort visuell aktualisieren
    setState(() {
      if (_favoritenIds.contains(kontakt.id)) {
        _favoritenIds.remove(kontakt.id);
      } else {
        _favoritenIds.add(kontakt.id);
      }
    });
  }

  void _navigateToFavorites() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Familien Stimme - Kontakte'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        automaticallyImplyLeading: false, // KEIN Zurück-Pfeil
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _ladeKontakte,
          ),
        ],
      ),
      body: Column(
        children: [
          // Umschalt-Button zu Favoriten
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: UmschaltButton(
              isFavoritenAnsicht: false,
              onPressed: _navigateToFavorites,
            ),
          ),
          const Divider(height: 1, thickness: 1),
          
          // Kontakte-Liste
          Expanded(child: _buildKontakteListe()),
        ],
      ),
      // KEINE Bottom Navigation - nur für Favoriten-Auswahl
    );
  }

  Widget _buildKontakteListe() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_kontakte.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contacts, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 20),
            Text(
              'Keine Kontakte gefunden',
              style: TextStyle(fontSize: 22, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _kontakte.length,
      itemBuilder: (context, index) {
        final kontakt = _kontakte[index];
        final istFavorit = _favoritenIds.contains(kontakt.id);
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          elevation: 1,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              child: Text(
                kontakt.name.isNotEmpty ? kontakt.name[0].toUpperCase() : '?',
              ),
            ),
            title: Text(
              kontakt.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.normal,
              ),
            ),
            subtitle: kontakt.telefon != null
                ? Text(
                    kontakt.telefon!,
                    style: const TextStyle(color: Colors.grey),
                  )
                : null,
            trailing: IconButton(
              icon: Icon(
                istFavorit ? Icons.star : Icons.star_border,
                color: istFavorit ? Colors.amber : Colors.grey,
                size: 30,
              ),
              onPressed: () => _toggleFavorit(kontakt),
            ),
          ),
        );
      },
    );
  }
}