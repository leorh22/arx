# Roadmap

Phases describe the proposed sequence of work. Checked tasks record verified progress. See the [README](../README.md) for the current implementation.

## Completed preparation

- [x] Create the Flutter and Dart project scaffold with an Android target.
- [x] Record initial [requirements](REQUIREMENTS.md) and the [threat model](SECURITY.md).
- [x] Complete the initial technical evaluation of architecture, candidate dependencies, encrypted storage, and key management. Record adopted directions and remaining decisions in [Architecture](ARCHITECTURE.md) and [Security](SECURITY.md).

## Upcoming stages

1. **Application structure and design system**
   - [ ] Establish feature folders and constructor-based composition. Build the centralized Material 3 design system with light, dark, and system themes.
2. **Fictional Web preview**
   - [ ] Create the dedicated Web entry point and in-memory data source. Verify that the preview builds and runs without production vault adapters.
3. **Core UI and navigation**
   - [ ] Build and validate the core screens, navigation, accessibility, and contrast using Flutter's built-in navigation and state tools.
4. **Secure storage and cryptography proof of concept**
   - [ ] Evaluate SQLCipher and the candidate cryptographic library using fictional data. Verify runtime engine detection, encrypted auxiliary files, backup consistency, migrations, restoration, and performance. Evaluate the device key adapter and biometric guarantees before selecting an implementation.
5. **Final storage and key management decisions**
   - [ ] Review proof of concept results and approve the storage and backup formats, key management, biometric policy, platform requirements, and dependencies. Confirm the initial release scope and priorities.
6. **Production vault implementation**
   - [ ] Implement vault creation, session authorization and locking, persistence, and approved unlock methods. Add item management, organization, search, generators, and backup and recovery flows as approved. Verify failure handling and security properties before Android release preparation.

Future features, Windows support, and encrypted cloud synchronization remain in [Requirements](REQUIREMENTS.md).
