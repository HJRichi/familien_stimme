# 🚀 Whisper Server Installation - FERTIG!

## ✅ WAS DU HAST:

### **Whisper Server läuft bereits!** 🎉
- Server: http://91.99.78.38:8000
- Status: ✅ ONLINE
- Model: base (aktuell)
- Empfohlen: **small** (bessere Qualität!)

---

## 📋 INSTALLATIONS-SCHRITTE:

### SCHRITT 1: Server auf "small" Model umstellen (EMPFOHLEN!)

**SSH zum Server:**
```bash
ssh root@91.99.78.38
```

**Container stoppen und neu starten mit small:**
```bash
# Alten Container stoppen
docker stop whisper
docker rm whisper

# Neu starten mit "small" Model
docker run -d \
  --name whisper \
  --restart unless-stopped \
  -p 8000:8000 \
  -e ASR_MODEL=small \
  -e ASR_ENGINE=faster_whisper \
  fedirz/faster-whisper-server:latest-cpu

# Status prüfen
docker logs whisper
```

**Warten bis:** "Uvicorn running on http://0.0.0.0:8000" erscheint (~30 Sekunden)

---

### SCHRITT 2: Flutter Dateien installieren

Ersetze diese Dateien in deinem Projekt:

1. **transcription_service.dart** → `/lib/services/transcription_service.dart`
   (NEU - für Whisper Server!)

2. **audio_service.dart** → `/lib/services/audio_service.dart`
   (Bleibt gleich wie vorher)

3. **record_screen.dart** → `/lib/screens/record_screen.dart`
   (Bleibt gleich wie vorher)

4. **pubspec.yaml** → Im Hauptverzeichnis
   (Neu: ohne google_speech, mit http)

---

### SCHRITT 3: Packages installieren & App bauen

```bash
flutter pub get
flutter clean
flutter run
```

---

## 🎯 SO FUNKTIONIERT ES:

1. 🎤 **Aufnahme starten** → Audio wird aufgenommen
2. 🗣️ **Sprechen** → Audio wird gespeichert
3. ⏹️ **Aufnahme stoppen** → Audio gespeichert
4. ⏳ **Transkription** → "🔄 Transkribiere Text..." (20-30 Sekunden bei small)
5. ✅ **Fertig!** → Text + Audio im Chat

---

## 💰 KOSTEN:

- **Server:** ~€5-7/Monat (Hetzner CX23)
- **Transkription:** KOSTENLOS (unbegrenzt!)
- **Keine Pay-per-Use**
- **Keine API Limits**
- **100% deine Kontrolle**

---

## 🎨 MODEL-WAHL:

Du kannst jederzeit das Model ändern (in transcription_service.dart):

```dart
static const String _model = 'small'; // ← HIER ÄNDERN!
```

**Optionen:**
- `tiny`: ⚡ 5s, aber ungenau ("Kliber Joggen")
- `base`: 🚀 7s, mittel ("Klipper Jorgen")
- `small`: ✅ 21s, gut ("lieber Jürgen") ← **EMPFOHLEN**
- `medium`: 🌟 62s, exzellent, aber LANGSAM

**Für Familie:** `small` ist perfekt! 🎯

---

## 🔧 LATER: Model auf Server wechseln

Du musst das Model **2x** ändern:

**A) Im Server (Docker):**
```bash
# Container neu starten mit anderem Model
docker stop whisper && docker rm whisper
docker run -d ... -e ASR_MODEL=medium ...
```

**B) In der App (Flutter):**
```dart
// transcription_service.dart Zeile 14
static const String _model = 'medium';
```

---

## ❓ PROBLEME?

### **"Keine Verbindung zum Server"**
```bash
# Server-Status prüfen
ssh root@91.99.78.38
docker ps
docker logs whisper

# Firewall prüfen
ufw status
```

### **"Transkription dauert ewig"**
- Model zu groß? → Wechsel zu `small`
- Server überlastet? → `docker stats` checken

### **"Text ist ungenau"**
- Model zu klein? → Wechsel zu `small` oder `medium`

---

## 🎉 FERTIG!

**Deine App hat jetzt:**
- ✅ Audio-Aufnahmen (Original-Stimme)
- ✅ Text-Transkription (zum Lesen)
- ✅ Eigener Server (keine Kosten pro Nutzung)
- ✅ Offline-fähig (Server erreichbar)
- ✅ Privat (deine Daten bleiben bei dir)

**Viel Spaß mit deiner Familien-App!** 👨‍👩‍👧‍👦💬🎤