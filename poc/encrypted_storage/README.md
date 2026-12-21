# Arx Storage PoC — Phase 3.2A

An independent Android-only Flutter diagnostic application for the initial SQLCipher integration smoke tests. Application ID `com.example.arx.storagepoc`. All test records are fictional. The parent Arx application, its dependencies, and its Android and Web entrypoints are independent of this experiment.

## Toolchain and dependency resolution

Validated on Windows 11 with Flutter 3.35.7, Dart 3.9.2, Gradle 8.12, JDK 21.0.12, AGP 8.10.1 and Kotlin 2.2.10. The APK uses Android API 24 minimum, compile/target API 36, Java/JVM target 11, NDK 27.0.12077973, and ARM64. SQLCipher's published Android manifest requires API 23. The experimental application keeps the parent project's Flutter and Dart versions.

The Maven coordinates are declared with strict versions. Gradle module metadata is used so that the published Android variant and transitives are resolved.

| Resolved component | Version | Repository |
| --- | --- | --- |
| `net.zetetic:sqlcipher-android` | 4.22.0 | Maven Central |
| `androidx.sqlite:sqlite` | 2.7.0 | Google Maven |
| `androidx.sqlite:sqlite-android` | 2.7.0 | Google Maven (Android variant) |
| `org.jetbrains.kotlin:kotlin-stdlib` | 2.2.10 | Maven Central |
| `androidx.annotation:annotation` / `annotation-jvm` | 1.9.1 | Google Maven |
| `org.jetbrains:annotations` | 23.0.0 | Maven Central |
| `com.android.application` (AGP) | 8.10.1 | Google Maven |
| Kotlin Gradle plugin | 2.2.10 | Gradle Plugin Portal / Maven Central |
| Flutter embedding (debug) | 1.0.0-035316565ad77281a75305515e4682e6c4c6f7ca | Flutter engine repository |
| `flutter_lints` (dev only) | 5.0.0 | pub.dev |

There are no direct third-party Dart runtime dependencies. See `pubspec.lock` for the exact independent Dart dependency graph. The ARM64 debug runtime configuration also resolved the following components through the Flutter embedding and Android libraries:

| Resolved group and artifacts | Version |
| --- | --- |
| `androidx.activity:activity` | 1.8.1 |
| `androidx.annotation:annotation-experimental` | 1.4.0 |
| `androidx.arch.core:core-common`, `core-runtime` | 2.2.0 |
| `androidx.collection:collection`, `androidx.concurrent:concurrent-futures` | 1.1.0 |
| `androidx.core:core`, `core-ktx` | 1.13.1 |
| `androidx.customview:customview`, `androidx.interpolator:interpolator`, `androidx.loader:loader`, `androidx.viewpager:viewpager`, `androidx.window.extensions.core:core` | 1.0.0 |
| `androidx.fragment:fragment` | 1.7.1 |
| `androidx.lifecycle:lifecycle-common`, `lifecycle-common-java8`, `lifecycle-livedata`, `lifecycle-livedata-core`, `lifecycle-livedata-core-ktx`, `lifecycle-process`, `lifecycle-runtime`, `lifecycle-viewmodel`, `lifecycle-viewmodel-savedstate` | 2.7.0 |
| `androidx.profileinstaller:profileinstaller` | 1.3.1 |
| `androidx.savedstate:savedstate` | 1.2.1 |
| `androidx.startup:startup-runtime`, `androidx.versionedparcelable:versionedparcelable` | 1.1.1 |
| `androidx.tracing:tracing` | 1.2.0 |
| `androidx.window:window`, `window-java` | 1.2.0 |
| `com.getkeepsafe.relinker:relinker` | 1.4.5 |
| `com.google.guava:listenablefuture` | 1.0 |
| `io.flutter:arm64_v8a_debug` | 1.0.0-035316565ad77281a75305515e4682e6c4c6f7ca |
| `org.jetbrains.kotlin:kotlin-stdlib-common` | 2.2.10 |
| `org.jetbrains.kotlin:kotlin-stdlib-jdk7`, `kotlin-stdlib-jdk8` | 1.8.20 |
| `org.jetbrains.kotlinx:kotlinx-coroutines-android`, `kotlinx-coroutines-bom`, `kotlinx-coroutines-core`, `kotlinx-coroutines-core-jvm` | 1.7.1 |

The full Gradle dependency report can be regenerated with the commands below. Neither `sqlite-framework` nor `sqlite-bundled` was resolved in this configuration.

The SQLCipher AAR metadata requires `minCompileSdk=36`. The AndroidX SQLite Android AAR requires `minCompileSdk=34` and AGP 8.1.1 or above. The POM for SQLCipher declares Kotlin stdlib 2.2.10 and AndroidX SQLite 2.7.0, and the AndroidX Android variant declares Kotlin stdlib 2.1.20 and AndroidX annotation 1.9.1. Gradle selected 2.2.10 for all stdlib uses. AGP 8.10.1 supports Kotlin 2.2, Gradle 8.12 and compile SDK 36. `checkDebugAarMetadata` passed with these exact dependencies.

## Artifact provenance and verification

On 2026-12-20 the official Maven Central SQLCipher AAR and Google Maven AndroidX AAR were resolved from the experimental Gradle build. The locally computed SHA-256 values match the corresponding published Gradle `.module` artifact hashes:

| Artifact | SHA-256 |
| --- | --- |
| `sqlcipher-android-4.22.0.aar` | `a3e7a7b853436fb00114b27e3e61724b1fe8dc67a03cdc24f62047d235839615` |
| `sqlite-android-2.7.0.aar` (cached as `sqlite.aar`) | `61694731fb7108d40e2b9ffbb72af21f8b3de33b4af304130cc62f42fa5e001d` |
| SQLCipher ARM64 `libsqlcipher.so` in the AAR | `1d79ced3c3feeafb7d4b296d8e235fcdc481a1699f100fe297d2108dafdce64c` |
| SQLCipher `4.22.0` POM | `9d7cdb5cadf7bd4819e5c2f6334ac24f63a3e01cca0f13c17b7bec071f6e5ff1` |
| SQLCipher `4.22.0` module metadata | `7634ae62e88890e7d1050c32f8b696e13138981414900c32141efe471d13d8d7` |
| AndroidX `sqlite-android:2.7.0` module metadata | `15f4ecc975059e6e9d568badfcfa1873c49b512460dbde7f526717f9e9518306` |

The SQLCipher AAR's detached Maven Central OpenPGP signature was verified with the existing Git for Windows `gpgv` executable. It returned `GOODSIG` and `VALIDSIG` on 2026-12-20. The signature is from the Zetetic maintainer Nick Parker (key fingerprint `61DEBD732F3F07771269972E2F87304808D40CEC`, key ID `2F87304808D40CEC`), also the verified signer of the official Android `v4.22.0` GitHub release tag. The complete fingerprint was corroborated through the maintainer's published proof and the public key fetched by fingerprint from the Ubuntu keyserver. The keyring and downloaded signature are kept under the ignored `build/inspection/` directory. No personal GPG keyring was modified. The general Zetetic software signing key is different from the Maven artifact signer.

The SQLCipher AAR contains `libsqlcipher.so` for ARM64, ARMv7, x86 and x86-64. Inspection of its ARM64 binary found the expected version strings 4.22.0, SQLite 3.55.0 and LibTomCrypt 1.18.2. These static observations complement the mandatory runtime checks. AndroidX SQLite supplies Java/Kotlin interfaces without a competing native SQLite library. A signature for the AndroidX AAR and independent source-to-binary reproducibility were not verified.

### Licensing

SQLCipher Community Edition is distributed under a BSD-style license. Its full copyright, conditions and disclaimer are included in `licenses/SQLCIPHER_COMMUNITY_EDITION_LICENSE.txt`, downloaded from Zetetic. AndroidX SQLite's Apache 2.0 license was extracted from the resolved AAR. LibTomCrypt 1.18.2 offers public-domain or WTFPL terms and its upstream license is included. SQLite and its Android bindings are public domain. The experimental UI exposes these notices through the open source licenses action. Kotlin stdlib is Apache 2.0 according to its published POM. Complete third-party notices and any distribution policy, including the other Flutter embedding transitives, require review before external distribution.

Sources:

- [SQLCipher for Android release and verified tag](https://github.com/sqlcipher/sqlcipher-android/releases/tag/v4.22.0)
- [SQLCipher Android on Maven Central](https://central.sonatype.com/artifact/net.zetetic/sqlcipher-android/4.22.0)
- [Published POM and Gradle metadata](https://repo.maven.apache.org/maven2/net/zetetic/sqlcipher-android/4.22.0/)
- [SQLCipher 4.22.0 announcement and provider matrix](https://www.zetetic.net/blog/2026/12/15/sqlcipher-4.22.0-and-5.0.0-rc.1-release/)
- [SQLCipher signature verification](https://www.zetetic.net/sqlcipher/verify/)
- [Release signer fingerprint proof](https://gist.github.com/developernotes/696ed0abce4652a8cb69)
- [AndroidX SQLite](https://developer.android.com/jetpack/androidx/releases/sqlite)
- [AGP 8.10 requirements](https://developer.android.com/build/releases/agp-8-10-0-release-notes)
- [Kotlin/AGP compatibility](https://developer.android.com/build/kotlin-support)
- [SQLCipher API](https://www.zetetic.net/sqlcipher/sqlcipher-api/)
- [Community Edition license](https://www.zetetic.net/sqlcipher/community/)
- [LibTomCrypt license](https://github.com/libtom/libtomcrypt/blob/v1.18.2/LICENSE)

## Architecture and smoke tests

`lib/main.dart` is the diagnostic UI. `lib/storage_poc.dart` defines the two no-argument MethodChannel calls and validates the returned report. `MainActivity.kt` registers `com.example.arx.storagepoc/storage`. A single background executor and process-wide atomic guard serialize runs and cleanup, including across activity recreation. `EncryptedStoragePoc.kt` owns the native storage tests. Only sanitized results, checked engine metadata and elapsed times cross the channel.

The service explicitly loads `sqlcipher` and verifies codec availability. Each run generates two independent 32-byte random native secrets using `SecureRandom`. They are passed to SQLCipher's byte-array keying API, which treats them as high-entropy database passphrases under its default key derivation scheme. Engine hooks require SQLCipher 4.22.0, SQLite 3.55.0, provider `libtomcrypt` 1.18.2, active encryption (`cipher_status=1`), memory temporary storage, and a successful schema read. These checks run on each native connection. An empty keyed probe establishes the engine identity before any fictional record insertion. A missing or incorrect mandatory result causes failure. The Java wrapper logger is disabled and the engine log level is set to `NONE` before keying. All SQL parameters are bound where applicable.

The ordered smoke tests are:

1. Native library loading and codec availability.
2. SQLCipher identification on an empty probe.
3. Encrypted database creation and table creation.
4. Fictional record insertion in a transaction.
5. Database closing, nonempty file and header check.
6. Reopening with the correct key in read-only mode.
7. Exact comparison of the inserted records.
8. Incorrect-key rejection via the expected SQLite corruption or not-a-database error.
9. File preservation (device ID, inode, size and SHA-256), followed by another successful correct-key read.
10. Rejection by ordinary Android SQLite on a content-verified experimental copy, with an independent in-memory positive control.
11. Cleanup of only known experimental artifacts and sidecars.

Each result is PASS, FAIL or SKIPPED. A failed prerequisite skips dependent steps, but cleanup is always attempted. The overall result is PASS only when all eleven checks pass. The Flutter client also validates the complete report and expected engine identity. The negative tests use read-only opens and preserve database files when a corruption error is reported. Keys are never serialized or transmitted and the owned arrays are cleared in the finalization path. The SQLCipher API and managed runtime may retain additional copies internally.

All database files are created in `context.noBackupFilesDir/storage_poc`. The APK disables Auto Backup and includes explicit cloud and device-transfer exclusions for Android 12+. The recognized files and journal sidecars are removed after every run and by the explicit clear action. Cleanup refuses unexpected entries and paths. It is logical file deletion. If the process is interrupted, the next run or a clear action can remove the previous experimental artifacts. No persistent master password, key management, unlock session or vault integration is present.

## Validation and manual Android run

Run these commands from `poc/encrypted_storage` using the configured Flutter SDK. Use the existing JDK 21 for Gradle. The global Flutter/Dart/Android settings are outside this project.

```powershell
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
Push-Location android
.\gradlew.bat :app:dependencies --configuration debugRuntimeClasspath '-Ptarget-platform=android-arm64' --console=plain
.\gradlew.bat :app:checkDebugAarMetadata '-Ptarget-platform=android-arm64' --console=plain
Pop-Location
flutter build apk --debug --target-platform android-arm64 --no-pub
```

For the Poco X3 NFC, manually install and launch the built debug APK with the following PowerShell commands. The unique application ID ensures the main Arx app can remain installed alongside it.

```powershell
$adb = Join-Path $env:LOCALAPPDATA 'Android\sdk\platform-tools\adb.exe'
& $adb devices -l
& $adb -s 8886dad5 install -r 'build\app\outputs\flutter-apk\app-debug.apk'
& $adb -s 8886dad5 shell am start -n com.example.arx.storagepoc/.MainActivity
```

Tap **Run tests**. The expected device result is `PASS` for all eleven tests, the displayed engine identity, and recorded durations. If a mandatory native check fails, the UI will display `FAIL` and sanitized information. Tap **Clear experimental artifacts** to validate the cleanup action. A successful run already clears its files.

For a debug-build filesystem check after the run:

```powershell
& $adb -s 8886dad5 shell run-as com.example.arx.storagepoc ls -la no_backup
```

The `storage_poc` directory should be absent after successful cleanup. Device installation and runtime tests have not been performed as part of the workstation validation. Flutter tests use a mocked MethodChannel and verify the UI, report contract and concurrency controls. They do not execute SQLCipher. APK packaging checks establish the presence of the expected ARM64 library, metadata and backup policies.

### Workstation validation results (2026-12-20)

| Check | Result |
| --- | --- |
| Dependency resolution with the independent lockfile | PASS |
| Published AAR hashes and SQLCipher OpenPGP signature | PASS |
| Dart formatting check | PASS, 3 files, 0 changes |
| `flutter analyze --no-pub` | PASS, no issues |
| `flutter test --no-pub` | PASS, 7 tests |
| Gradle ARM64 debug runtime dependency inspection | PASS |
| `:app:checkDebugAarMetadata` | PASS |
| ARM64 debug APK compilation | PASS |
| APK inspection | PASS, ARM64 only, expected native library and license assets present |
| Native smoke suite on the physical Poco X3 NFC | PENDING |

Final debug APK: `build/app/outputs/flutter-apk/app-debug.apk`, 75,038,884 bytes. SHA-256 for this build is `e14ac0493a1a52b6dff0f13ba3ca24d6ddfb897f2835d2c20fbe6c5763d9122e`. The SHA-256 of its packaged `lib/arm64-v8a/libsqlcipher.so` equals the value extracted from the verified AAR. The packaged manifest has application ID `com.example.arx.storagepoc`, min SDK 24, target SDK 36, `allowBackup=false`, `fullBackupContent=false` and data extraction rules. No ordinary SQLite native library is bundled. The debug build includes Flutter and a Vulkan validation library for ARM64.

Gradle emitted non-blocking warnings during setup about SDK XML tooling versions, duplicate Android SDK platform/platform-tools directories and Gradle features deprecated for Gradle 9. No SDK directories or global toolchain settings were changed.

## Limitations and next decision

Phase 3.2A is a smoke-test harness for fictional data on a debug build. It does not establish production security. Device verification is pending. The encrypted header and negative read tests are limited evidence of file encryption. Auxiliary-file content inspections, interruption/recovery, wrong-engine substitution tests, performance benchmarking, memory and logging observation, key management, backup/restore, migration, interoperability, and release-build hardening require separately approved phases. The ephemeral in-memory secrets are not designed for persistence. There is no claim of secure erasure on flash storage. Review ongoing SQLCipher and dependency advisories before production adoption.
