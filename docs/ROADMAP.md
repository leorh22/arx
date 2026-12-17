# Roadmap

Phases describe the proposed sequence of work. Checked tasks record verified progress. See the [README](../README.md) for the current implementation.

## Completed preparation

- [x] Create the Flutter and Dart project scaffold with an Android target.
- [x] Record initial [requirements](REQUIREMENTS.md) and the [threat model](SECURITY.md).
- [x] Complete the initial technical evaluation of architecture, candidate dependencies, encrypted storage, and key management. Record adopted directions and remaining decisions in [Architecture](ARCHITECTURE.md) and [Security](SECURITY.md).

## Implementation stages

1. **Application structure and design system**
   - [x] Establish feature-first folders and separate entry-point composition. Verify the centralized Material 3 design system with light and dark themes that follow the system setting.
2. **Fictional Web preview**
   - [x] Build the dedicated Web entry point with fictional data in memory. Verify both startup flows in widget tests and check that the entry points have isolated import graphs.
3. **Core UI and navigation**
   - [x] Build the preview tab shell, Home and Items browsing, read-only item details, and the New item type chooser. Verify routing, filtering, counts, sorting, and masking in widget tests.
   - [x] Add Generator and Settings layouts with example generator settings and an in-memory appearance choice. Verify the theme modes, color contrast, and compact layouts with large text.
   - [ ] Implement and validate item creation and editing, password generation, and production navigation when the corresponding functionality is available.
4. **Secure storage and cryptography proof of concept**
   - [ ] Evaluate SQLCipher and the candidate cryptographic library using fictional data. Verify runtime engine detection, encrypted auxiliary files, backup consistency, migrations, restoration, and performance. Evaluate the device key adapter and biometric guarantees before selecting an implementation.
5. **Final storage and key management decisions**
   - [ ] Review proof of concept results and approve the storage and backup formats, key management, biometric policy, platform requirements, and dependencies. Confirm the initial release scope and priorities.
6. **Production vault implementation**
   - [ ] Implement vault creation, session authorization and locking, persistence, and approved unlock methods. Add item management, organization, search, generators, and backup and recovery flows as approved. Verify failure handling and security properties before Android release preparation.

Future features, Windows support, and encrypted cloud synchronization remain in [Requirements](REQUIREMENTS.md).
