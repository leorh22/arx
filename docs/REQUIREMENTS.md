# Requirements

These are product requirements, not claims about the current implementation. The initial release scope and feature priorities are proposed until approved.

## Confirmed product requirements

- Arx is a private, offline-first, multipurpose digital vault. All core functions must work without internet access or mandatory account registration.
- Android is the primary target. Windows is a future target. Web is limited to development interface previews using fictional data and is not a production vault.
- No advertising, analytics, or unnecessary telemetry. The initial interface is English-only.
- Security and privacy take priority over convenience; see [Security](SECURITY.md).
- The vault must be designed to support login credentials, payment cards, secure notes, identities, personal documents, SSH keys, API credentials, software licenses, Wi-Fi credentials, recovery codes, bank accounts, and custom items over time. Support for these types is phased, not present today.

## Proposed initial release scope

- Vault creation and onboarding; master password; encrypted local storage; optional emergency recovery key; biometric unlocking; automatic locking.
- Login credentials, payment cards, and secure notes with create, read, update, and delete operations and custom fields.
- Search, favorites, categories, folders, tags, and recently deleted items.
- Password and passphrase generators.
- Encrypted local backup and restoration. Import and export require explicit security safeguards, including clear warnings and controlled handling of any plaintext format.
- Light, dark, and system themes.

## Future features

Additional item types, TOTP, password history, encrypted attachments, password auditing, multiple vaults, Android autofill, encrypted cloud backups, cross-device synchronization, Windows support, browser extensions, and passkeys. Future cloud features must use end-to-end encryption.

## Interface and quality requirements

- A modern, polished, minimal interface using customized Material 3 components and consistent typography, spacing, iconography, and reusable components. 1Password is a visual and UX reference; Arx must have its own identity and must not copy proprietary assets or branding.
- Approved primary accent: Cobalt `#3975F6`. Proposed complements: Cobalt Light `#6B9AFF`, Cobalt Dark `#245DD5`, Dark Background `#111318`, Dark Surface `#1C2028`, Light Background `#F5F6F8`, Light Surface `#FFFFFF`, Success `#22C55E`, Warning `#F59E0B`, and Error `#EF4444`.
- Inter is a candidate typeface, not an approved dependency. Accessibility, contrast, navigation, and screen layouts need design validation.
- Maintain modular, readable Flutter and Dart code. Keep platform services separate from the interface. Do not use real credentials in development or tests.
