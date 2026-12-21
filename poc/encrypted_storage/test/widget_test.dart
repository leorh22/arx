import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storagepoc/main.dart';
import 'package:storagepoc/storage_poc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(storageChannel, null));

  testWidgets('Initial screen exposes the diagnostic actions', (tester) async {
    await tester.pumpWidget(const StoragePocApp());
    expect(find.text('Arx Storage PoC'), findsOneWidget);
    expect(find.text('Overall: Not run'), findsOneWidget);
    expect(find.text('Run tests'), findsOneWidget);
    expect(find.text('Clear experimental artifacts'), findsOneWidget);
  });

  testWidgets('Run tests displays verified results and engine metadata', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(storageChannel, (call) async {
      expect(call.method, 'runTests');
      expect(call.arguments, isNull);
      return _report();
    });
    await tester.pumpWidget(const StoragePocApp());
    await tester.tap(find.text('Run tests'));
    await tester.pumpAndSettle();
    expect(find.text('Overall: PASS'), findsOneWidget);
    expect(find.text('SQLCipher version: 4.22.0 community'), findsOneWidget);
    expect(find.text('SQLite version: 3.55.0'), findsOneWidget);
    expect(find.text('Cryptographic provider: libtomcrypt'), findsOneWidget);
    expect(find.text('Execution duration: 123 ms'), findsOneWidget);
  });

  testWidgets('Concurrent run and cleanup actions are disabled', (
    tester,
  ) async {
    final pending = Completer<Object?>();
    var calls = 0;
    messenger.setMockMethodCallHandler(storageChannel, (call) {
      calls++;
      expect(call.method, 'runTests');
      return pending.future;
    });
    await tester.pumpWidget(const StoragePocApp());
    await tester.tap(find.text('Run tests'));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
    expect(calls, 1);
    pending.complete(_report());
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('Cleanup calls the separate native action', (tester) async {
    messenger.setMockMethodCallHandler(storageChannel, (call) async {
      expect(call.method, 'clearArtifacts');
      expect(call.arguments, isNull);
      return null;
    });
    await tester.pumpWidget(const StoragePocApp());
    await tester.tap(find.text('Clear experimental artifacts'));
    await tester.pumpAndSettle();
    expect(find.text('Experimental artifacts cleared.'), findsOneWidget);
    expect(find.text('Overall: Not run'), findsOneWidget);
  });

  testWidgets('Platform error yields failure without displaying raw details', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(storageChannel, (_) async {
      throw PlatformException(
        code: 'NATIVE_UNAVAILABLE',
        message: 'raw native detail',
      );
    });
    await tester.pumpWidget(const StoragePocApp());
    await tester.tap(find.text('Run tests'));
    await tester.pumpAndSettle();
    expect(find.text('Overall: FAIL'), findsOneWidget);
    expect(find.textContaining('raw native detail'), findsNothing);
  });

  test('A failed or skipped mandatory test prevents overall success', () {
    for (final status in ['FAIL', 'SKIPPED']) {
      final report = _report();
      (report['tests'] as List<Map<String, Object?>>)[1]['status'] = status;
      expect(StorageReport.fromMap(report).passed, isFalse);
    }
  });

  test('A missing test or unexpected encryption engine prevents success', () {
    final incomplete = _report();
    (incomplete['tests'] as List<Map<String, Object?>>).removeLast();
    expect(() => StorageReport.fromMap(incomplete), throwsFormatException);
    final wrongEngine = _report();
    (wrongEngine['engine'] as Map<String, String>)['provider'] = 'unknown';
    expect(StorageReport.fromMap(wrongEngine).passed, isFalse);
  });
}

Map<String, Object?> _report() => {
  'passed': true,
  'durationMs': 123,
  'engine': {
    'cipher': '4.22.0 community',
    'sqlite': '3.55.0',
    'provider': 'libtomcrypt',
    'providerVersion': '1.18.2',
  },
  'tests': [
    for (final name in testNames)
      <String, Object?>{
        'name': name,
        'status': 'PASS',
        'durationMs': 10,
        'error': null,
      },
  ],
};
