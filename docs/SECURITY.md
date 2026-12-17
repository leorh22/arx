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
- Biometric unlock must be cryptographically bound to platform-protected key material, rather than accepting an authentication boolean as proof of key access.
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

## Candidate technologies, pending evaluation

Argon2id for password-based key derivation; AES-256-GCM for authenticated encryption; a CSPRNG for random key generation; Android Keystore for platform-protected keys; Android BiometricPrompt for biometric authentication; and SQLite with appropriate cryptographic protection for local persistence. These are candidates, not selected libraries, parameters, or an approved storage design.

## Unresolved security decisions

- Key wrapping and backup format, versioning, migration, and restore compatibility.
- Password derivation parameters and validation against target Android devices.
- How biometric key access and invalidation behave across device changes, enrollment changes, and lockouts.
- Recovery key representation, verification, rotation, and safe user guidance.
- Exact locking, clipboard, screenshot, memory clearing, import/export, and operating system backup policies across supported platforms.
- Integrity and rollback handling for local data and future synchronization; security review and release criteria.
