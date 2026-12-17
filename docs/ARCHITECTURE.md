# Architecture

The directions below guide future implementation. Production currently shows a vault availability screen. The development preview composes the vault UI with fictional in-memory data. Both entry points share the Material app and theme. See [Security](SECURITY.md) for key management and [Roadmap](ROADMAP.md) for implementation stages.

## Adopted architecture

- Organize code by feature and apply a simplified Clean Architecture. Separate presentation, domain, data, and infrastructure where the responsibilities justify a boundary. Keep core vault operations offline and independent of registration.
- Presentation handles rendering, navigation, and view state. Domain services own vault rules and session transitions. Data handles persistence, transactions, and mapping. Infrastructure adapts the database, cryptographic libraries, file system, and platform APIs. Data and infrastructure can live together until separating them adds value.
- Inject dependencies through constructors and compose them at the application entry point. Use interfaces at meaningful boundaries, such as persistence and device key access, where implementations can vary or tests need substitutes. Keep simple operations direct.
- The vault service enforces authorization independently of routes and UI state. Keep cryptographic keys out of presentation state.
- Use separate entry points and dependency composition for production and the fictional Web preview. Share UI components where useful. The Web entry point uses fictional data in memory and excludes production vault, persistence, key access, and import implementations from its import graph.

## Initial UI implementation

- Use Flutter's built-in `Navigator` and use `ValueNotifier` or `ChangeNotifier` where shared or reactive state calls for it.
- The preview composes a reusable tab shell in `lib/app/` with screens under each feature's presentation folder. The shell keeps tab widgets mounted to preserve browsing state. The preview owns the fictional dataset and theme choice in memory and supplies data and navigation callbacks to the screens.
- Build a centralized, customized Material 3 design system for theme tokens and reusable components. Follow the [interface requirements](REQUIREMENTS.md).
- Keep the UI foundation free of new dependencies. Retain Flutter 3.35.7 and Dart 3.9.2, the SDK versions verified during the evaluation. Upgrade only when necessary and explicitly approved.

## Dependency strategy

- Defer Riverpod and GoRouter until concrete state management or navigation requirements justify them.
- Evaluate `cryptography` during secure vault work. Evaluate `cryptography_flutter` only if performance measurements justify native acceleration.
- Evaluate Drift and `path_provider` during persistence work. Drift's recommended encrypted backend differs from SQLCipher, so verify the specific integration if both are considered. Treat a directory API and OS backup exclusions as separate controls.
- Evaluate `flutter_secure_storage` against a dedicated Android Keystore adapter. The [biometric requirements](SECURITY.md#biometric-unlocking) apply to either path.
- Evaluate stable, portable identifiers and the need for a dependency such as `uuid` before finalizing the vault data format.

## Encrypted storage proof of concept

SQLCipher is the preferred candidate for the first proof of concept because page encryption can protect sensitive metadata and indexes while preserving local SQL search. Production adoption requires separate approval. Authenticated encryption per record remains an alternative. If evaluated, include sensitive metadata in the encrypted payload and measure search in memory. Defer combining both approaches until a concrete requirement justifies the added complexity.

Verify the actual encryption engine loaded at runtime and fail closed when it is unavailable. Validate protection of the database, WAL, journals, and temporary files with the packaged Android build. Test consistent encrypted backups, migration, interruption, and restoration. Record performance and integration results before approving a storage engine, data format, schema, or migration design.
