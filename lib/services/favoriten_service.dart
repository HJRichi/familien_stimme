import 'dart:convert'; // Für jsonEncode/jsonDecode
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kontakt_model.dart';

class FavoritenService {
  static const String _favoritenKey = 'gespeicherte_favoriten';

  // Favoriten speichern
  static Future<void> speichereFavoriten(List<KontaktModel> favoriten) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Liste zu JSON konvertieren
    final favoritenListe = favoriten.map((kontakt) => kontakt.toMap()).toList();
    
    // Als JSON-String speichern
    await prefs.setString(_favoritenKey, jsonEncode(favoritenListe));
  }

  // Favoriten laden
  static Future<List<KontaktModel>> ladeFavoriten() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_favoritenKey);
    
    if (jsonString == null || jsonString.isEmpty) {
      return []; // Keine Favoriten gespeichert
    }
    
    try {
      final liste = jsonDecode(jsonString) as List;
      return liste.map((item) => KontaktModel.fromMap(item)).toList();
    } catch (e) {
      print('Fehler beim Laden der Favoriten: $e');
      return [];
    }
  }

  // Einzelnen Kontakt als Favorit speichern/entfernen
  static Future<void> toggleFavorit(KontaktModel kontakt) async {
    final alleFavoriten = await ladeFavoriten();
    
    // Prüfen ob Kontakt bereits ein Favorit ist
    final index = alleFavoriten.indexWhere((f) => f.id == kontakt.id);
    
    if (index >= 0) {
      // Entfernen
      alleFavoriten.removeAt(index);
    } else {
      // Hinzufügen
      alleFavoriten.add(kontakt.kopiereMitFavorit(true));
    }
    
    await speichereFavoriten(alleFavoriten);
  }

  // Prüfen ob ein Kontakt ein Favorit ist
  static Future<bool> istFavorit(KontaktModel kontakt) async {
    final alleFavoriten = await ladeFavoriten();
    return alleFavoriten.any((f) => f.id == kontakt.id);
  }
}