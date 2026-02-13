import '../models/kontakt_model.dart';

class MockKontakteService {
  static List<KontaktModel> getMockKontakte() {
    return [
      KontaktModel(
        id: '1',
        name: 'Mama',
        telefon: '+49 123 456789',
      ),
      KontaktModel(
        id: '2', 
        name: 'Papa',
        telefon: '+49 987 654321',
      ),
      KontaktModel(
        id: '3',
        name: 'Anna (Tochter)',
        telefon: '+49 555 123456',
      ),
      KontaktModel(
        id: '4',
        name: 'Tom (Sohn)',
        telefon: '+49 555 654321',
      ),
      KontaktModel(
        id: '5',
        name: 'Oma',
        telefon: '+49 321 987654',
      ),
      KontaktModel(
        id: '6',
        name: 'Opa',
        telefon: '+49 321 123789',
      ),
    ];
  }
}