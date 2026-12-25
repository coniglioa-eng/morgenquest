# MorgenQuest (Flutter Android Projekt)

Dieses ZIP-Archiv enthält den kompletten Flutter-Quellcode für **MorgenQuest** sowie einen automatischen **GitHub Actions Workflow**, mit dem du dir eine installierbare Android-`.apk` direkt in der Cloud bauen kannst (ohne Android Studio auf dem eigenen PC).

## Inhalt
- `pubspec.yaml` – Konfiguration & Pakete
- `lib/main.dart` – Komplette App (Login, Heute, Feed, Freunde, Profil/Kalender/Badges, Mehr)
- `lib/quests.dart` – Alle 64 kuratierten Morgen-Quests & `Europe/Berlin` 08:00-Uhr-Logik
- `lib/theme.dart` – Ruhiges Light- & Dark-Mode-Theme
- `android/app/src/main/AndroidManifest.xml` – Android-Berechtigungen (Internet, Kamera, Galerie)
- `.github/workflows/build_apk.yml` – Automatischer Cloud-APK-Build über GitHub Actions

## Option A: APK in der Cloud bauen (GitHub Actions – empfohlen)
1. Erstelle auf [GitHub](https://github.com) ein neues Repository (z. B. `morgenquest`).
2. Lade alle Dateien aus diesem ZIP hoch (inklusive des versteckten Ordners `.github/workflows/`).
3. Gehe im Repository oben auf **Actions** → **Build Android APK** → **Run workflow**.
4. Nach ca. 2–3 Minuten findest du unter **Artifacts** die fertige Datei **`morgenquest-release-apk`** (`app-release.apk`) zum Herunterladen und Installieren auf deinem Android-Handy.

## Option B: Lokal auf dem PC bauen
```bash
flutter create --platforms=android .
flutter pub get
flutter build apk --release
```
Die fertige APK liegt danach unter `build/app/outputs/flutter-apk/app-release.apk`.
