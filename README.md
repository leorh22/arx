# Arx

Arx is a private, offline-first, multipurpose digital vault built with Flutter and Dart. Android is the primary target. Windows is a future target. Web is reserved for development previews with fictional data.

The production app currently shows a vault availability notice. The separate Web preview supports browsing fictional items, viewing item details, and choosing a theme for the current session. Both entry points share the Material 3 themes and default to the system theme. Vault creation, authentication, encryption, and persistence are pending. Release scope and priorities remain proposed until approved.

## Development

Run these commands from the repository root with the configured Flutter SDK.

```sh
flutter pub get
```

Start the production entry point on a connected Android device or emulator. Use `flutter devices` to find its ID and replace `ANDROID_DEVICE_ID` below.

```sh
flutter run -d ANDROID_DEVICE_ID --target=lib/main.dart
```

Start the fictional Web preview in Chrome.

```sh
flutter run -d chrome --target=lib/main_preview.dart
```

Use fictional data in the preview. A local preview build and the project checks can be run with these commands.

```sh
flutter analyze
flutter test
flutter build web --target=lib/main_preview.dart --no-pub
```

## Documentation

- [Requirements](docs/REQUIREMENTS.md)
- [Security and threat model](docs/SECURITY.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Roadmap](docs/ROADMAP.md)
