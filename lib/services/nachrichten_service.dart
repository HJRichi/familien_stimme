import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/nachricht_model.dart';

/// Service zum Speichern und Laden von Nachrichten
///
/// Nutzt SharedPreferences als einfache lokale Datenbank
class NachrichtenService {
  static const String _nachrichtenKey = 'nachrichten';

  /// Lade alle Nachrichten für einen Kontakt
  static Future<List<NachrichtModel>> ladeNachrichten(String kontaktId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nachrichtenJson = prefs.getStringList(_nachrichtenKey) ?? [];

      // Parse alle Nachrichten
      final alleNachrichten = nachrichtenJson
          .map((json) => NachrichtModel.fromMap(jsonDecode(json)))
          .toList();

      // Filter für diesen Kontakt
      final kontaktNachrichten = alleNachrichten
          .where((n) => n.kontaktId == kontaktId)
          .toList();

      // Sortiere nach Zeitstempel (älteste zuerst)
      kontaktNachrichten.sort((a, b) => a.zeitstempel.compareTo(b.zeitstempel));

      return kontaktNachrichten;
    } catch (e) {
      print('Fehler beim Laden der Nachrichten: $e');
      return [];
    }
  }

  /// Speichere oder aktualisiere eine Nachricht
  static Future<void> speichereNachricht(NachrichtModel nachricht) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nachrichtenJson = prefs.getStringList(_nachrichtenKey) ?? [];

      // Parse alle Nachrichten
      final alleNachrichten = nachrichtenJson
          .map((json) => NachrichtModel.fromMap(jsonDecode(json)))
          .toList();

      // Prüfe ob Nachricht schon existiert
      final existingIndex = alleNachrichten.indexWhere((n) => n.id == nachricht.id);

      if (existingIndex >= 0) {
        // Update existierende Nachricht
        alleNachrichten[existingIndex] = nachricht;
        print('📝 Nachricht aktualisiert: ${nachricht.id}');
      } else {
        // Neue Nachricht hinzufügen
        alleNachrichten.add(nachricht);
        print('✅ Neue Nachricht gespeichert: ${nachricht.id}');
      }

      // Zurück zu JSON konvertieren
      final updatedJson = alleNachrichten
          .map((n) => jsonEncode(n.toMap()))
          .toList();

      // Speichern
      await prefs.setStringList(_nachrichtenKey, updatedJson);
    } catch (e) {
      print('❌ Fehler beim Speichern der Nachricht: $e');
      rethrow;
    }
  }

  /// Lösche eine Nachricht
  static Future<void> loescheNachricht(String nachrichtId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nachrichtenJson = prefs.getStringList(_nachrichtenKey) ?? [];

      // Parse alle Nachrichten
      final alleNachrichten = nachrichtenJson
          .map((json) => NachrichtModel.fromMap(jsonDecode(json)))
          .toList();

      // Entferne Nachricht
      alleNachrichten.removeWhere((n) => n.id == nachrichtId);

      // Zurück zu JSON konvertieren
      final updatedJson = alleNachrichten
          .map((n) => jsonEncode(n.toMap()))
          .toList();

      // Speichern
      await prefs.setStringList(_nachrichtenKey, updatedJson);

      print('🗑️ Nachricht gelöscht: $nachrichtId');
    } catch (e) {
      print('❌ Fehler beim Löschen der Nachricht: $e');
      rethrow;
    }
  }

  /// Aktualisiere Status einer Nachricht (z.B. istVersendet)
  static Future<void> aktualisierenNachricht(NachrichtModel nachricht) async {
    await speichereNachricht(nachricht);
  }

  /// Lösche alle Nachrichten für einen Kontakt
  static Future<void> loescheAlleNachrichtenFuerKontakt(String kontaktId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nachrichtenJson = prefs.getStringList(_nachrichtenKey) ?? [];

      // Parse alle Nachrichten
      final alleNachrichten = nachrichtenJson
          .map((json) => NachrichtModel.fromMap(jsonDecode(json)))
          .toList();

      // Entferne alle Nachrichten für diesen Kontakt
      alleNachrichten.removeWhere((n) => n.kontaktId == kontaktId);

      // Zurück zu JSON konvertieren
      final updatedJson = alleNachrichten
          .map((n) => jsonEncode(n.toMap()))
          .toList();

      // Speichern
      await prefs.setStringList(_nachrichtenKey, updatedJson);

      print('🗑️ Alle Nachrichten für Kontakt gelöscht: $kontaktId');
    } catch (e) {
      print('❌ Fehler beim Löschen aller Nachrichten: $e');
      rethrow;
    }
  }

  /// NEU: Lösche WIRKLICH alle Nachrichten (alle Kontakte!)
  static Future<void> loescheAlleNachrichten() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_nachrichtenKey);
      print('🗑️ ALLE Nachrichten gelöscht (alle Kontakte)');
    } catch (e) {
      print('❌ Fehler beim Löschen aller Nachrichten: $e');
      rethrow;
    }
  }

  /// Zähle ungelesene Nachrichten für einen Kontakt
  static Future<int> zaehleUngeleseneNachrichten(String kontaktId) async {
    final nachrichten = await ladeNachrichten(kontaktId);
    return nachrichten.where((n) => !n.istGesendet && !n.istVersendet).length;
  }
}