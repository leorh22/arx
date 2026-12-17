# Arx

Arx is a private, offline-first, multipurpose digital vault built with Flutter and Dart. Android is the primary target; Windows is a future target. Web is for development previews with fictional data only and is not a production platform.

The repository currently contains a basic Flutter interface with a sample item. Vault creation, encryption, persistence, and other product features are not implemented. Release scope and priorities remain proposed until approved.

## Development

From the repository root, with a configured Flutter SDK:

```sh
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
```

The Chrome command is only for interface previews. Use fictional data; do not enter real credentials.

## Documentation

- [Requirements](docs/REQUIREMENTS.md)
- [Security and threat model](docs/SECURITY.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Roadmap](docs/ROADMAP.md)
