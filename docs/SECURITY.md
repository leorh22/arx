# Security and initial threat model

This document defines requirements and candidate approaches. No security mechanism described here is implemented or validated in the current repository.

## Assets and objectives

Assets include vault contents and sensitive metadata, the vault encryption key, master password, recovery key, platform-protected key material, and encrypted backups. The objectives are confidentiality, integrity, recoverability, and user control of local data. Encryption alone cannot guarantee availability.

## Trust boundaries

- The user enters secrets into the app on a device whose operating system and hardware security services have their own trust boundary.
- Vault files, local backups, exports, clipboard, temporary files, and operating system backups can cross from app-controlled storage to less trusted storage.
- Biometric and device key services are platform-controlled; their result must be tied to cryptographic key access.
- Future cloud storage and synchronization servers are untrusted with plaintext; Web previews use fictional data only.
- Third-party packages, build tools, and release infrastructure enter the software supply chain.

## Security requirements

- Never persist the master password in plaintext. Generate a separate vault encryption key using a cryptographically secure random source. Protect access to that key through independent cryptographic unlock mechanisms for the master password and, if enabled, the emergency recovery key.
- Generate the optional recovery key cryptographically. Support regeneration and revocation for the current vault, with appropriate reauthentication for sensitive changes. Recovery requires the original vault or a compatible backup; email-based cryptographic recovery is excluded. Old backups may remain accessible with old credentials or recovery keys, even after current-vault rotation.
- Biometric unlock must be cryptographically bound to the operation that releases the vault key. See [Biometric unlocking](#biometric-unlocking).
- Use authenticated encryption and cryptographically secure randomness; do not implement custom cryptographic algorithms. Protect vault content and sensitive metadata at rest, including backups.
- Minimize exposure in memory, logs, caches, clipboard, and temporary files. Never log passwords, cryptographic keys, or other secrets. Provide automatic locking, clipboard clearing, and screen protection where supported. Prevent unintended inclusion of sensitive data in operating system backups.
- Treat import and export as sensitive operations: require deliberate user action, clear disclosure of plaintext risks, protected temporary handling, and suitable reauthentication. Backups must be encrypted and restoration must detect corruption or tampering.
- Future cloud features must maintain end-to-end encryption so storage providers do not receive plaintext vault data or usable decryption keys.

## Threats, proposed mitigations, and residual risks

Proposed mitigations are design directions, not implementation claims.

| Threat | Proposed mitigation | Residual risk or limitation |
| --- | --- | --- |
| Lost or stolen device | Encrypt vault data at rest; lock automatically; protect key material with platform services where applicable; exclude sensitive data from OS backups. | An unlocked or compromised device can expose data. |
| Offline password guessing | Use a memory-hard password derivation scheme and calibrated parameters for the master-password unlock path. | Weak passwords remain guessable; hardware and future attacks can change the cost. |
| Vault or backup tampering | Use authenticated encryption and validate backup format and integrity before restoration. | Malicious deletion, rollback to an older valid backup, and denial of service may remain possible. |
| Malicious applications | Reduce clipboard lifetime, protect screens where supported, and limit exported data and shared files. | Accessibility services, overlays, malware, and other privileged apps may still observe unlocked data. |
| Clipboard and screenshot exposure | Clear copied secrets after a defined interval and apply supported screen protections. | Users, other apps, system features, and external cameras may still capture visible or copied data. |
| Compromised cloud storage | Require end-to-end encryption and authenticated backup or sync data before any cloud feature ships. | Attackers may delete or withhold data and may observe account or traffic metadata. |
| Dependency and supply chain compromise | Evaluate packages, minimize dependencies, review updates, and use reproducible release controls where feasible. | A malicious dependency or compromised build environment can defeat app-level controls. |
| Rooted device or compromised OS | Keep secrets in memory only as needed and use available hardware-backed protections. | The app cannot reliably protect plaintext while executing on a hostile OS. |
| Unlocked vault | Lock on inactivity or backgrounding and clear in-memory secrets where feasible. | Visible content and active process memory are exposed during use. |
| Recovery key exposure | Generate a high-entropy key, disclose it once through a controlled flow, and support current-vault revocation and regeneration. | A copied key may unlock accessible old backups; revocation cannot retroactively change them. |
| Data loss or backup corruption | Offer encrypted local backups, verify restore integrity, and test recovery flows. | Lost master and recovery keys, missing backups, storage failure, or corrupted copies can make data unrecoverable. |

## Key management design

Argon2id for password-based key derivation and AES-256-GCM for authenticated key wrapping or record encryption are candidates. Use a cryptographically secure random generator for the independent vault key, salts, and recovery key. Each enabled unlock path must have an independent wrapping mechanism. Version the envelopes and authenticate their context, such as the vault identity, purpose, and format version. When evaluating GCM, verify nonce uniqueness per key across concurrent writes, crashes, and restored copies. Salt and version the password KDF, bound the cost accepted from untrusted files, and measure the work on target devices before choosing parameters.

Require reauthentication and atomic updates when changing credentials. Rewrapping changes how an existing vault key can be recovered. Vault key rotation replaces the key and requires re-encrypting affected data or rotating the protected key hierarchy as appropriate. If a previous credential and its envelope have been exposed, rewrapping alone leaves a way to recover the same underlying key. Revocation applies to the current vault. Older compatible copies may still be unlocked with the credentials or recovery key they were created with.

### Biometric unlocking

Evaluate an Android Keystore key whose use is bound to a cryptographic operation authorized through `BiometricPrompt` and its `CryptoObject`. A successful `local_auth` boolean alone is insufficient. Compare `flutter_secure_storage` with a narrow native adapter. The evaluated plugin version offers a mode for fresh authorization per operation. Verify the exact configuration, including authenticator selection, caching, fallback, invalidation, and reset behavior, before relying on it.

Prefer validating a strict biometric policy on API 30 and above first. Behavior differs on older Android versions, and Class 3 biometrics, hardware backing, and StrongBox depend on the device. Keep password unlock available when biometric requirements cannot be met. Test cancellation, lockout, enrollment changes, and restore on another device. Device-bound biometric keys do not provide portable backup recovery.

### Session and storage safeguards

- On locking, invalidate the session and reject stale asynchronous results. Close database handles and workers, release key references, and clear transient data as far as practical. Dart's managed memory cannot guarantee erasure of every copy, so minimize copies and plaintext lifetime.
- Explicitly exclude sensitive files, wrapped keys, and associated database files from Android Auto Backup and device transfer as applicable. Verify the exclusion rules on supported versions and test transfer separately from user-initiated encrypted restore.
- Restore only a consistent, encrypted backup after authentication and integrity checks. An older authentic snapshot can pass those checks. Define how to detect or communicate rollback and how to avoid replacing the only recoverable copy after a failed restore.
- Verify resolved dependencies and native binary provenance, checksums, and licenses. Test the packaged Android build for the expected encrypted database engine and confirm that vault access fails closed if it is missing. See the [storage proof of concept](ARCHITECTURE.md#encrypted-storage-proof-of-concept).

## Unverified guarantees

The evaluation reviewed documentation and source. Package resolution, packaged binaries, auxiliary file protection, KDF performance, recovery flows, and biometric behavior have yet to be tested on target devices. Independent audit coverage for the exact artifacts has not been verified.

## Unresolved security decisions

- Storage engine, key hierarchy and envelope format, backup format, versioning, migration, and restore compatibility.
- Cryptographic libraries, password derivation parameters, and how to validate them on target Android devices.
- Biometric adapter, minimum API for biometric unlock, allowed authenticators, and hardware requirements.
- Recovery key representation, verification, rotation, and safe user guidance.
- Exact locking, clipboard, screenshot, memory clearing, import/export, and operating system backup policies across supported platforms.
- Integrity and rollback handling for local data and future synchronization; security review and release criteria.
