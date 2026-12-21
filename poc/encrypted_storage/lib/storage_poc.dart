import 'package:flutter/services.dart';

const storageChannel = MethodChannel('com.example.arx.storagepoc/storage');

const testNames = [
  'Native library loading',
  'SQLCipher engine identification',
  'Encrypted database creation',
  'Fictional record insertion',
  'Database closing',
  'Reopening with the correct key',
  'Verification of inserted records',
  'Rejection of an incorrect key',
  'Incorrect-key file preservation',
  'Ordinary SQLite rejection',
  'Safe artifact cleanup',
];

class StorageReport {
  const StorageReport({
    required this.passed,
    required this.durationMs,
    required this.engine,
    required this.tests,
  });

  factory StorageReport.fromMap(Map<Object?, Object?> map) {
    final tests = (map['tests'] as List<Object?>)
        .map((value) => StorageTest.fromMap(value as Map<Object?, Object?>))
        .toList(growable: false);
    if (tests.length != testNames.length ||
        !List.generate(
          tests.length,
          (index) => tests[index].name == testNames[index],
        ).every((matches) => matches)) {
      throw const FormatException('Incomplete test report.');
    }
    final rawEngine = map['engine'];
    final engine = rawEngine == null
        ? null
        : Map<String, String>.from(rawEngine as Map<Object?, Object?>);
    final durationMs = map['durationMs'] as int;
    if (durationMs < 0) throw const FormatException('Invalid test duration.');
    final passed =
        map['passed'] == true &&
        engine != null &&
        (engine['cipher'] == '4.22.0' ||
            engine['cipher'] == '4.22.0 community') &&
        engine['sqlite'] == '3.55.0' &&
        engine['provider'] == 'libtomcrypt' &&
        engine['providerVersion'] == '1.18.2' &&
        tests.every((test) => test.status == 'PASS');
    return StorageReport(
      passed: passed,
      durationMs: durationMs,
      engine: engine,
      tests: tests,
    );
  }

  final bool passed;
  final int durationMs;
  final Map<String, String>? engine;
  final List<StorageTest> tests;
}

class StorageTest {
  const StorageTest(this.name, this.status, this.durationMs, this.error);

  factory StorageTest.fromMap(Map<Object?, Object?> map) {
    final status = map['status'] as String;
    final duration = map['durationMs'] as int;
    if (!const ['PASS', 'FAIL', 'SKIPPED'].contains(status) || duration < 0) {
      throw const FormatException('Invalid test result.');
    }
    return StorageTest(
      map['name'] as String,
      status,
      duration,
      map['error'] as String?,
    );
  }

  final String name;
  final String status;
  final int durationMs;
  final String? error;
}

Future<StorageReport> runStorageTests() async {
  final result = await storageChannel.invokeMethod<Map<Object?, Object?>>(
    'runTests',
  );
  if (result == null) throw const FormatException('Missing test report.');
  return StorageReport.fromMap(result);
}

Future<void> clearExperimentalArtifacts() =>
    storageChannel.invokeMethod<void>('clearArtifacts');
