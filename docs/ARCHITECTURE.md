# Architecture

This is a conceptual architecture for planning. Storage format, libraries, state management, database schema, cryptographic parameters, and platform integration remain undecided. See [Security](SECURITY.md) for requirements and threats.

## Goals and constraints

- Keep core vault operations offline and independent of registration or network access.
- Separate interface, vault domain logic, persistence, and platform-specific services so Android can ship first and Windows can be evaluated later.
- Treat Web as a fictional-data interface preview only; it is not a production vault implementation.
- Support multiple item types over time without committing now to a schema or migration design.
- Keep code modular and maintainable without unnecessary abstraction. Sensitive metadata needs protection alongside item contents.

## Conceptual vault lifecycle

1. **Create:** Generate an independent random vault encryption key. Establish master-password-based access and optionally generate an emergency recovery key. Persist only appropriately protected key material and encrypted vault data.
2. **Unlock:** Verify and use one authorized cryptographic unlock path to obtain the vault key. A biometric path, if available, must release platform-protected key material rather than rely on a boolean result.
3. **Use:** Decrypt only what is needed for an active operation, manage items locally, and minimize plaintext exposure. Search and organization must respect protection of sensitive metadata.
4. **Lock:** Stop access to the vault key and clear transient secrets where feasible, including clipboard content after a defined period.
5. **Change access:** Require appropriate reauthentication to change master-password access, biometric access, or the optional recovery key. Regeneration or revocation updates the current vault; older backups can retain earlier access paths.
6. **Back up and restore:** Produce encrypted, integrity-protected backups. Restore only from a compatible backup after authorization and validation; recovery cannot reconstruct a missing vault without such a copy.

The vault key is independent of the master password. Each enabled access method must protect access to it cryptographically. Exact wrapping, rotation, persistence, and backup protocols require design and review before implementation.

## Pending design work

Evaluate storage and cryptographic libraries, lifecycle handling, platform security APIs, import/export formats, item representation, backup compatibility, and test strategy. Record and approve decisions before building the secure vault. Future cloud sync must preserve end-to-end encryption and offline operation.
