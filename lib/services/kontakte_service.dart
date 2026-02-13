import 'package:flutter_contacts/flutter_contacts.dart';
import '../models/kontakt_model.dart';

class KontakteService {
  // Echte Kontakte vom Handy laden
  static Future<List<KontaktModel>> ladeKontakte() async {
    try {
      // Permission anfragen
      if (await FlutterContacts.requestPermission()) {
        // Kontakte laden (mit Telefonnummern)
        final contacts = await FlutterContacts.getContacts(
          withProperties: true,
        );
        
        // Zu unserem Model konvertieren
        return contacts.map((contact) {
          return KontaktModel(
            id: contact.id,
            name: contact.displayName.isNotEmpty 
                ? contact.displayName 
                : 'Unbekannter Kontakt',
            telefon: contact.phones.isNotEmpty 
                ? contact.phones.first.number 
                : null,
          );
        }).toList();
      } else {
        print('Kontakte-Berechtigung verweigert');
        return [];
      }
    } catch (e) {
      print('Fehler beim Laden der Kontakte: $e');
      return [];
    }
  }
}