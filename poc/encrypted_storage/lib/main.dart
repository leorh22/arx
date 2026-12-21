import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'storage_poc.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    for (final entry in const {
      'SQLCipher': 'SQLCIPHER_COMMUNITY_EDITION_LICENSE.txt',
      'LibTomCrypt': 'LIBTOMCRYPT_LICENSE.txt',
      'AndroidX SQLite': 'ANDROIDX_SQLITE_LICENSE.txt',
      'SQLite': 'SQLITE_NOTICE.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        entry.key,
      ], await rootBundle.loadString('licenses/${entry.value}'));
    }
  });
  runApp(const StoragePocApp());
}

class StoragePocApp extends StatelessWidget {
  const StoragePocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arx Storage PoC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3975F6),
        useMaterial3: true,
      ),
      home: const StoragePocScreen(),
    );
  }
}

class StoragePocScreen extends StatefulWidget {
  const StoragePocScreen({super.key});

  @override
  State<StoragePocScreen> createState() => _StoragePocScreenState();
}

class _StoragePocScreenState extends State<StoragePocScreen> {
  StorageReport? _report;
  bool _busy = false;
  bool _operationFailed = false;
  String? _message;

  Future<void> _execute({required bool runTests}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
      if (runTests) {
        _report = null;
        _operationFailed = false;
      }
    });
    try {
      if (runTests) {
        final report = await runStorageTests();
        if (mounted) setState(() => _report = report);
      } else {
        await clearExperimentalArtifacts();
        if (mounted) {
          setState(() => _message = 'Experimental artifacts cleared.');
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _operationFailed = true;
          _message = error is PlatformException && error.code == 'BUSY'
              ? 'An experimental operation is already running.'
              : 'Experimental operation failed. No valid result was returned.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final engine = report?.engine;
    final overall = _busy
        ? 'Running…'
        : _operationFailed || (report != null && !report.passed)
        ? 'FAIL'
        : report?.passed == true
        ? 'PASS'
        : 'Not run';
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Arx Storage PoC'),
        actions: [
          IconButton(
            tooltip: 'Open source licenses',
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'Arx Storage PoC',
            ),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Android SQLCipher smoke tests',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : () => _execute(runTests: true),
              child: const Text('Run tests'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : () => _execute(runTests: false),
              child: const Text('Clear experimental artifacts'),
            ),
            if (_busy) const LinearProgressIndicator(),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall: $overall',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: overall == 'FAIL' ? colors.error : null,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Execution duration: ${report == null ? '—' : '${report.durationMs} ms'}',
                    ),
                    Text('SQLCipher version: ${engine?['cipher'] ?? '—'}'),
                    Text('SQLite version: ${engine?['sqlite'] ?? '—'}'),
                    Text(
                      'Cryptographic provider: ${engine?['provider'] ?? '—'}',
                    ),
                    Text(
                      'Provider version: ${engine?['providerVersion'] ?? '—'}',
                    ),
                  ],
                ),
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: 8),
              Text(
                _message!,
                style: TextStyle(color: _operationFailed ? colors.error : null),
              ),
            ],
            const SizedBox(height: 16),
            Text('Test results', style: Theme.of(context).textTheme.titleLarge),
            for (var index = 0; index < testNames.length; index++)
              _TestTile(name: testNames[index], result: report?.tests[index]),
          ],
        ),
      ),
    );
  }
}

class _TestTile extends StatelessWidget {
  const _TestTile({required this.name, required this.result});

  final String name;
  final StorageTest? result;

  @override
  Widget build(BuildContext context) {
    final test = result;
    final status = test?.status ?? 'Not run';
    final color = status == 'FAIL' ? Theme.of(context).colorScheme.error : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(name),
      subtitle: test == null
          ? null
          : Text(test.error ?? '${test.durationMs} ms'),
      trailing: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
