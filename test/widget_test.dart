import 'package:arx/app/theme/app_theme.dart';
import 'package:arx/features/vault/presentation/widgets/password_card.dart';
import 'package:arx/main.dart' as production;
import 'package:arx/main_preview.dart' as preview;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Production starts with the English availability notice', (
    tester,
  ) async {
    production.main();
    await tester.pumpAndSettle();

    expect(find.text('Arx'), findsOneWidget);
    expect(
      find.text('Vault functionality is not available yet.'),
      findsOneWidget,
    );
    expect(find.text('Development preview · Fictional data'), findsNothing);
    expect(find.byType(PasswordCard), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Preview starts with English labels and fictional items', (
    tester,
  ) async {
    preview.main();
    await tester.pumpAndSettle();

    expect(find.text('Development preview · Fictional data'), findsOneWidget);
    expect(find.text('My Password Vault'), findsOneWidget);
    expect(find.text('Search passwords'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.byType(PasswordCard), findsNWidgets(2));
    expect(find.text('Orbit Studio'), findsOneWidget);
    expect(find.text('alex@orbit.example'), findsOneWidget);
    expect(find.text('Juniper Notes'), findsOneWidget);
    expect(find.text('sam@juniper.example'), findsOneWidget);
    expect(
      find.text('Vault functionality is not available yet.'),
      findsNothing,
    );

    await tester.enterText(find.byType(TextField), ' ORBIT ');
    await tester.pumpAndSettle();
    expect(find.byType(PasswordCard), findsOneWidget);
    expect(find.text('Orbit Studio'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'no match');
    await tester.pumpAndSettle();
    expect(find.byType(PasswordCard), findsNothing);
    expect(find.text('No matching items.'), findsOneWidget);
  });

  for (final (name, start) in [
    ('Production', production.main),
    ('Preview', preview.main),
  ]) {
    testWidgets('$name follows the system light and dark themes', (
      tester,
    ) async {
      final dispatcher = tester.platformDispatcher;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      dispatcher.platformBrightnessTestValue = Brightness.light;
      start();
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
      expect(app.theme, AppTheme.light);
      expect(app.darkTheme, AppTheme.dark);

      ThemeData activeTheme() =>
          Theme.of(tester.element(find.byType(Scaffold)));
      expect(activeTheme().useMaterial3, isTrue);
      expect(activeTheme().brightness, Brightness.light);

      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(activeTheme().brightness, Brightness.dark);
    });
  }

  test('Theme foregrounds and input borders meet contrast targets', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final colors = theme.colorScheme;
      for (final background in [
        theme.scaffoldBackgroundColor,
        colors.surface,
      ]) {
        for (final foreground in [
          colors.onSurface,
          colors.onSurfaceVariant,
          colors.primary,
        ]) {
          expect(_contrast(foreground, background), greaterThanOrEqualTo(4.5));
        }
        expect(_contrast(colors.outline, background), greaterThanOrEqualTo(3));
      }
      expect(
        _contrast(colors.onPrimary, colors.primary),
        greaterThanOrEqualTo(4.5),
      );
    }
  });
}

double _contrast(Color first, Color second) {
  final luminances = [first.computeLuminance(), second.computeLuminance()]
    ..sort();
  return (luminances.last + 0.05) / (luminances.first + 0.05);
}
