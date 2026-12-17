import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Production imports only its screen and the shared app and theme', () {
    final files = _localImportGraph('main.dart');
    expect(files, contains(_productionScreen));
    expect(
      files,
      everyElement(
        anyOf(
          'main.dart',
          _productionScreen,
          'app/arx_app.dart',
          startsWith('app/theme/'),
        ),
      ),
    );
  });

  test('Preview imports only fictional data and presentation code', () {
    final files = _localImportGraph('main_preview.dart');
    expect(files, contains('preview/fictional_vault_items.dart'));
    expect(files, contains('preview/vault_preview_screen.dart'));
    expect(files, contains('app/app_shell.dart'));
    expect(files, isNot(contains(_productionScreen)));
    expect(
      files,
      everyElement(
        anyOf([
          'main_preview.dart',
          'preview/fictional_vault_items.dart',
          'preview/vault_preview_screen.dart',
          'app/arx_app.dart',
          'app/app_shell.dart',
          startsWith('shared/widgets/'),
          startsWith('features/vault/presentation/'),
          startsWith('features/generator/presentation/'),
          startsWith('features/settings/presentation/'),
          startsWith('app/theme/'),
        ]),
      ),
    );
  });
}

const _productionScreen =
    'features/vault/presentation/screens/vault_unavailable_screen.dart';

Set<String> _localImportGraph(String entrypoint) {
  final lib = Directory('lib').absolute.uri;
  final scanned = <String>{};
  final pending = [lib.resolve(entrypoint)];
  final directive = RegExp(
    r'^\s*(?:import|export|part)\s+[^;]+;',
    multiLine: true,
  );
  final quotedUri = RegExp(r'''['"]([^'"]+)['"]''');

  while (pending.isNotEmpty) {
    final file = pending.removeLast();
    expect(file.toString(), startsWith(lib.toString()));
    final relativePath = file.path.substring(lib.path.length);
    if (!scanned.add(relativePath)) continue;

    final source = File.fromUri(file).readAsStringSync();
    for (final match in directive.allMatches(source)) {
      for (final uri in quotedUri.allMatches(match[0]!)) {
        final target = uri[1]!;
        if (target.startsWith('package:arx/')) {
          pending.add(lib.resolve(target.substring('package:arx/'.length)));
        } else if (!Uri.parse(target).hasScheme) {
          pending.add(file.resolve(target));
        } else {
          expect(target, startsWith('package:flutter/'), reason: relativePath);
        }
      }
    }
  }
  return scanned;
}
