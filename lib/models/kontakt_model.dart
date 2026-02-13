// import 'package:contacts_service/contacts_service.dart';

class KontaktModel {
  final String id;
  final String name;
  final String? telefon;
  final bool isFavorit;

  KontaktModel({
    required this.id,
    required this.name,
    this.telefon,
    this.isFavorit = false,
  });

/*

  // Von Contact (contacts_service) zu unserem Model konvertieren
  factory KontaktModel.fromContact(Contact contact) {
    return KontaktModel(
      id: contact.identifier ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: contact.displayName ?? 'Unbekannter Kontakt',
      telefon: contact.phones?.isNotEmpty == true 
          ? contact.phones!.first.value 
          : null,
    );
  }

*/

  // Kopie mit geändertem Favoriten-Status
  KontaktModel kopiereMitFavorit(bool neuerStatus) {
    return KontaktModel(
      id: id,
      name: name,
      telefon: telefon,
      isFavorit: neuerStatus,
    );
  }

  // Für JSON-Speicherung
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'telefon': telefon,
      'isFavorit': isFavorit,
    };
  }

  // Von JSON zurück zu Model
  factory KontaktModel.fromMap(Map<String, dynamic> map) {
    return KontaktModel(
      id: map['id'],
      name: map['name'],
      telefon: map['telefon'],
      isFavorit: map['isFavorit'] ?? false,
    );
  }
}