# reading_app

Flutter mobile client for an English reading-learning app. Offline-first, JWT-authenticated, with article list, reader, vocabulary, favorites, and reading-progress statistics.

## Features

- Article list with category and difficulty filters
- Markdown reader with inline images
- Reading progress auto-saved every 30s
- "Mark as complete" button (FAB) at end of each article
- Vocabulary list with manual add and bulk paste
- Favorites list
- Statistics: total reading time, completed count, vocabulary size
- Offline-first: all reads and writes go to local Drift SQLite
- Background sync: pushes local changes and pulls server deltas via `last-write-wins by version`
- Token refresh on 401 with auto-logout on session expiry

## Tech Stack

| Layer | Library | Version |
|---|---|---|
| Framework | Flutter | 3.24+ |
| State | flutter_bloc | 8.1.6 |
| Local DB | drift / drift_flutter | 2.20+ |
| HTTP | dio | 5.7 |
| Auth | jwt (decoded via /api/auth/refresh) | - |
| Secure storage | flutter_secure_storage | 9.2 |
| Connectivity | connectivity_plus | 6.1 |
| Routing | go_router | 14.8 |
| Models | freezed / json_serializable | 2.5 / 6.9 |
| Markdown | flutter_markdown | 0.7.7 |
| Value equality | equatable | 2.0 |
| i18n / dates | intl | 0.19 |

## Project Structure

```
reading_app/
├── lib/
│   ├── main.dart                  # entry
│   ├── bootstrap.dart             # builds AppDependencies
│   ├── app/
│   │   ├── view/app.dart          # MaterialApp.router
│   │   ├── di/                    # DI container
│   │   ├── bloc/app_bloc.dart     # global session state
│   │   └── routes/                # go_router config
│   ├── core/
│   │   ├── database/              # Drift database + 6 DAOs
│   │   ├── network/               # dio + JWT interceptor + DTOs
│   │   ├── storage/               # SecureStorage impl
│   │   ├── sync/                  # sync engine (last-write-wins)
│   │   ├── constants/
│   │   └── theme/
│   ├── models/                    # freezed data models
│   ├── repositories/              # blocs <-> dao/api bridge
│   ├── features/                  # UI by feature module
│   │   ├── splash/                # launch screen (full-screen flash.png)
│   │   ├── auth/                  # login, register
│   │   ├── home/                  # 4-tab bottom-nav shell + side drawer
│   │   ├── articles/              # list + detail + filter + "mark complete" FAB
│   │   ├── vocabulary/            # vocab list + add
│   │   ├── favorites/             # favorites list
│   │   └── stats/                 # statistics
│   └── widgets/                   # shared widgets
├── android/                       # AndroidManifest has usesCleartextTraffic="true"
├── assets/
│   ├── reading.png                # app icon source
│   └── flash.png                  # launch screen source
├── tools/
│   ├── scaffold.py                # CLI code generator
│   └── templates/                 # 4 scaffold templates
├── test/
└── pubspec.yaml
```

## Quick Start

### Prerequisites
- Flutter 3.24+
- Android SDK + an emulator (or a physical device with USB debugging)

### Install and run

```bash
flutter pub get
flutter run
```

### Point at a backend

Edit `lib/core/network/api_config.dart` and set the default `baseUrl`:

| Target | Value |
|---|---|
| Android emulator | `http://10.0.2.2:8089` |
| Physical device via USB | `adb reverse tcp:8089 tcp:8089`, then `http://127.0.0.1:8089` |
| Physical device via WiFi | `http://<your-pc-lan-ip>:8089` |

### Default credentials (dev mock)

```
admin / admin123
```

## Build

```bash
# Android APK
flutter build apk --release

# Android App Bundle (Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release
```

## Testing

```bash
flutter analyze    # static analysis
flutter test       # unit tests
```

## Deployment

1. Generate a keystore for signing:
   ```bash
   keytool -genkey -v -keystore android/upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Add credentials to `android/key.properties`
3. Configure `signingConfigs` in `android/app/build.gradle`
4. `flutter build appbundle --release`
5. Upload to Google Play Console

For iOS, create certificates and a Provisioning Profile in Apple Developer Center, then archive in Xcode.

## Scaffold CLI

Generate standardized code modules:

```bash
python tools/scaffold.py                  # list templates
python tools/scaffold.py create vocab_card flipcard
python tools/scaffold.py create article_module essay
```

See [tools/README.md](tools/README.md) for details.
