# Roadmap

Phases are incremental planning steps, not committed release dates or finalized priorities. Checked tasks reflect only what is verifiable in this repository; see the [README](../README.md) for current status.

1. **Project preparation**
   - [x] Create the Flutter and Dart project scaffold with an Android target.
   - [ ] Define development conventions and supported target configurations.
2. **Requirements and threat modeling**
   - [x] Record initial [requirements](REQUIREMENTS.md) and [threat model](SECURITY.md).
   - [ ] Review and approve initial release scope, priorities, and security assumptions.
3. **Architecture and dependency evaluation**
   - [x] Record conceptual [architecture](ARCHITECTURE.md) and pending decisions.
   - [ ] Evaluate libraries, platform services, storage, backup formats, and cryptographic parameters; approve decisions before implementation.
4. **Design system and interface foundations**
   - [ ] Validate accessibility, contrast, navigation, and screen designs.
   - [ ] Build the original Material 3 design system with light, dark, and system themes.
5. **Secure vault and key management**
   - [ ] Implement and review vault creation, encrypted local storage, master-password access, optional recovery-key access, biometric access, and automatic locking.
6. **Item management**
   - [ ] Implement login credentials, payment cards, secure notes, custom fields, and create/read/update/delete flows.
7. **Organization and search**
   - [ ] Add search, favorites, categories, folders, tags, and recently deleted items.
8. **Password generation and additional security features**
   - [ ] Add password and passphrase generators, reauthentication flows, clipboard clearing, and supported screen protection.
9. **Backup and recovery**
   - [ ] Implement encrypted local backup and verified restoration, plus safeguarded import/export and recovery-key rotation.
10. **Testing, hardening, and Android release preparation**
    - [ ] Test security properties and failure cases, review dependencies and platform configuration, and prepare an Android release.
11. **Future platform support and cloud synchronization**
    - [ ] Evaluate additional item types, TOTP, password history, attachments, auditing, multiple vaults, and Android autofill.
    - [ ] Evaluate Windows, browser extensions, passkeys, encrypted cloud backup, and cross-device synchronization.
