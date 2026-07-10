# 📍 501 Cache — Belize Scavenger Hunt

A community scavenger hunt app for Belize. Drop caches, leave clues, find them, check in.

Built with Flutter + Convex.

---

## Stack

- **Flutter 3.x** — Cross-platform (Android APK for now)
- **CartoDB Dark Matter** — Sexy free map tiles, no API key
- **Convex** — Real-time backend (you already know this)
- **geolocator** — GPS pinning
- **flutter_map** — Map rendering

---

## Setup

### 1. Convex Backend

```bash
npm install -g convex
cd 501_cache
npx convex dev
```

This spins up your Convex project and generates the `_generated/` folder.
Copy your deployment URL — looks like `https://happy-animal-123.convex.site`

### 2. Update the Flutter constant

Open `lib/constants.dart` and replace:

```dart
const String kConvexUrl = 'https://YOUR_DEPLOYMENT.convex.site';
```

With your actual URL from step 1.

### 3. Flutter setup

```bash
flutter pub get
flutter run                      # test on device
flutter build apk --release      # build APK for Redmi 15
```

APK lands at: `build/app/outputs/flutter-apk/app-release.apk`

### 4. Install on Redmi 15

Enable: **Settings → Additional Settings → Developer options → Install via USB**
or just ADB:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Screens

| Screen | What it does |
|--------|-------------|
| Onboarding | Pick a trail name (stored locally, one-time) |
| Map | Dark Belize map with all cache pins. Teal = others, Gold = yours |
| Cache Bottom Sheet | Tap any pin → see clue + check-ins → I Was Here! |
| Drop Cache | Auto-pins your GPS, pick type emoji, write clue, drop it |

---

## Later / Ideas

- [ ] Photo upload per cache (Convex file storage)
- [ ] Leaderboard screen (top hunters by found count)
- [ ] Flagging / moderation
- [ ] Push notifications when someone finds your cache
- [ ] Cache difficulty rating
- [ ] Seasonal BZ events / special caches

---

Made in Belize 🇧🇿
