# Google Cloud Speech-to-Text Setup Anleitung

## Schritt 1: Google Cloud Account erstellen
1. Gehe zu: https://console.cloud.google.com
2. Klicke auf "Get started for free" (oder melde dich an)
3. Aktiviere die 90-Tage-Testphase mit $300 Guthaben (kostenlos!)

## Schritt 2: Neues Projekt erstellen
1. Oben links: Projekt-Auswahl anklicken
2. "Neues Projekt" → Name: "Familien Stimme"
3. Projekt erstellen

## Schritt 3: Speech-to-Text API aktivieren
1. Im Menü (☰) → "APIs & Services" → "Library"
2. Suche nach "Cloud Speech-to-Text API"
3. Klicke auf die API
4. Klicke "ENABLE" / "AKTIVIEREN"

## Schritt 4: Service Account erstellen
1. Im Menü (☰) → "IAM & Admin" → "Service Accounts"
2. "+ CREATE SERVICE ACCOUNT"
3. Name: "familien-stimme-stt"
4. "CREATE AND CONTINUE"
5. Role: "Cloud Speech Client"
6. "DONE"

## Schritt 5: JSON Key herunterladen
1. Klicke auf den gerade erstellten Service Account
2. Tab "KEYS"
3. "ADD KEY" → "Create new key"
4. Key type: "JSON"
5. "CREATE"
6. **JSON-Datei wird heruntergeladen** → SICHER AUFBEWAHREN!

## Schritt 6: JSON Key in Flutter einbinden
Die heruntergeladene Datei (z.B. "familien-stimme-stt-123abc.json") muss in die App:

### Android:
1. Kopiere die JSON-Datei nach: `android/app/src/main/assets/`
2. Falls `assets` Ordner nicht existiert, erstelle ihn!
3. Benenne die Datei um in: `google_credentials.json`

### Wichtig:
⚠️ Die JSON-Datei enthält geheime Keys!
⚠️ NIEMALS in Git committen!
⚠️ Füge zu .gitignore hinzu: `android/app/src/main/assets/google_credentials.json`

## Kosten:
- Erste 60 Minuten/Monat: KOSTENLOS
- Danach: $0.006 pro 15 Sekunden = ~$1.44 pro Stunde
- Für Familiengebrauch: Sollte kostenlos bleiben!

## Fertig!
Wenn du die JSON-Datei hast, sag mir Bescheid → Dann implementiere ich den Code!