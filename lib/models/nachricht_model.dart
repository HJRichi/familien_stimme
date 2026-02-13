class NachrichtModel {
  final String id;
  final String kontaktId;
  final String kontaktName;
  final bool istGesendet; // true = von mir, false = empfangen
  final String audioPfad;
  final String textInhalt; // Speech-to-Text Ergebnis
  final DateTime zeitstempel;
  final bool istVersendet; // true = gesendet, false = pending
  final String? bezugsNachrichtId; // Für Antworten

  NachrichtModel({
    required this.id,
    required this.kontaktId,
    required this.kontaktName,
    required this.istGesendet,
    required this.audioPfad,
    required this.textInhalt,
    required this.zeitstempel,
    this.istVersendet = false,
    this.bezugsNachrichtId,
  });

  // Kopie mit geänderten Werten
  NachrichtModel copyWith({
    String? id,
    String? kontaktId,
    String? kontaktName,
    bool? istGesendet,
    String? audioPfad,
    String? textInhalt,
    DateTime? zeitstempel,
    bool? istVersendet,
    String? bezugsNachrichtId,
  }) {
    return NachrichtModel(
      id: id ?? this.id,
      kontaktId: kontaktId ?? this.kontaktId,
      kontaktName: kontaktName ?? this.kontaktName,
      istGesendet: istGesendet ?? this.istGesendet,
      audioPfad: audioPfad ?? this.audioPfad,
      textInhalt: textInhalt ?? this.textInhalt,
      zeitstempel: zeitstempel ?? this.zeitstempel,
      istVersendet: istVersendet ?? this.istVersendet,
      bezugsNachrichtId: bezugsNachrichtId ?? this.bezugsNachrichtId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kontaktId': kontaktId,
      'kontaktName': kontaktName,
      'istGesendet': istGesendet,
      'audioPfad': audioPfad,
      'textInhalt': textInhalt,
      'zeitstempel': zeitstempel.toIso8601String(),
      'istVersendet': istVersendet,
      'bezugsNachrichtId': bezugsNachrichtId,
    };
  }

  factory NachrichtModel.fromMap(Map<String, dynamic> map) {
    return NachrichtModel(
      id: map['id'],
      kontaktId: map['kontaktId'],
      kontaktName: map['kontaktName'],
      istGesendet: map['istGesendet'],
      audioPfad: map['audioPfad'],
      textInhalt: map['textInhalt'],
      zeitstempel: DateTime.parse(map['zeitstempel']),
      istVersendet: map['istVersendet'] ?? false,
      bezugsNachrichtId: map['bezugsNachrichtId'],
    );
  }
}