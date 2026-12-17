import 'package:arx/app/app_shell.dart';
import 'package:arx/app/theme/app_theme.dart';
import 'package:arx/features/vault/presentation/vault_item.dart';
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
    expect(find.text('Development preview'), findsNothing);
    expect(find.byType(AppShell), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets(
    'Preview Home shows English labels and searches across item types',
    (tester) async {
      await _startPreview(tester);

      expect(find.text('Arx'), findsOneWidget);
      expect(find.text('Development preview'), findsOneWidget);
      expect(find.text('Search anything'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('alex@orbit.example'), findsOneWidget);
      expect(find.text('My Password Vault'), findsNothing);
      expect(
        find.text('Vault functionality is not available yet.'),
        findsNothing,
      );

      await _search(tester, '  READER@PINE.EXAMPLE  ');
      expect(find.text('Search results'), findsOneWidget);
      expect(find.text('Pine Library'), findsOneWidget);
      expect(find.text('Orbit Studio'), findsNothing);

      await _search(tester, 'no match');
      expect(find.text('No items match your search.'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Favorites'), findsOneWidget);
    },
  );

  testWidgets('All four tabs are reachable and Items retains its search', (
    tester,
  ) async {
    await _startPreview(tester);
    await _selectTab(tester, 'Items');
    expect(find.text('All items'), findsOneWidget);
    await _search(tester, 'juniper');

    await _selectTab(tester, 'Generator');
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Passphrase'), findsOneWidget);
    expect(find.textContaining('Generation is unavailable'), findsOneWidget);

    await _selectTab(tester, 'Settings');
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Security'), findsOneWidget);

    await _selectTab(tester, 'Home');
    expect(find.text('Your vault'), findsOneWidget);
    await _selectTab(tester, 'Items');
    expect(find.text('Juniper Notes'), findsOneWidget);
    expect(find.text('Atlas Card'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'juniper',
    );
  });

  testWidgets(
    'Items combines search, category and favorites and clears empty results',
    (tester) async {
      await _startPreview(tester);
      await _selectTab(tester, 'Items');
      expect(find.text('Alex Example'), findsOneWidget);
      expect(find.text('Weekend Checklist'), findsOneWidget);

      await tester.tap(find.text('All categories'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logins'));
      await tester.pumpAndSettle();
      expect(find.text('Pine Library'), findsOneWidget);
      expect(find.text('Orbit Studio'), findsOneWidget);
      expect(find.text('Atlas Card'), findsNothing);

      await tester.tap(find.text('Favorites only'));
      await tester.pumpAndSettle();
      expect(find.text('Pine Library'), findsNothing);
      expect(find.text('Orbit Studio'), findsOneWidget);
      await _search(tester, 'pine');
      expect(find.text('No items match your filters.'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Pine Library'), findsOneWidget);
      expect(find.text('Atlas Card'), findsOneWidget);
    },
  );

  testWidgets('Items toggles alphabetical sort order', (tester) async {
    await _startPreview(tester);
    await _selectTab(tester, 'Items');
    double y(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(y('Alex Example'), lessThan(y('Atlas Card')));

    await tester.tap(find.text('A–Z'));
    await tester.pumpAndSettle();
    expect(find.text('Z–A'), findsOneWidget);
    expect(y('Alex Example'), greaterThan(y('Atlas Card')));
  });

  testWidgets('Home reports accurate category counts and opens a category', (
    tester,
  ) async {
    await _startPreview(tester);
    final logins = find.widgetWithText(ListTile, 'Logins');
    await _scrollTo(tester, logins);
    for (final (type, count) in [
      (VaultItemType.login, '2 items'),
      (VaultItemType.paymentCard, '1 item'),
      (VaultItemType.secureNote, '2 items'),
      (VaultItemType.identity, '1 item'),
    ]) {
      final tile = find.widgetWithText(ListTile, type.category);
      expect(
        find.descendant(of: tile, matching: find.text(count)),
        findsOneWidget,
      );
    }

    await tester.tap(logins);
    await tester.pumpAndSettle();
    expect(find.text('All items'), findsOneWidget);
    expect(find.text('Pine Library'), findsOneWidget);
    expect(find.text('Atlas Card'), findsNothing);
  });

  testWidgets('See all opens Items with the favorites filter', (tester) async {
    await _startPreview(tester);
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('All items'), findsOneWidget);
    expect(tester.widget<FilterChip>(find.byType(FilterChip)).selected, isTrue);
    expect(find.text('Orbit Studio'), findsOneWidget);
    expect(find.text('Pine Library'), findsNothing);
  });

  testWidgets(
    'Item details mask, reveal and hide fictional fields and support back',
    (tester) async {
      await _startPreview(tester);
      await tester.tap(find.text('Orbit Studio'));
      await tester.pumpAndSettle();

      expect(find.text('Item details'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('https://orbit.example'), findsOneWidget);
      expect(find.text('••••••••'), findsOneWidget);
      expect(find.text('DEMO-ORBIT-PASSWORD'), findsNothing);
      await tester.tap(find.byTooltip('Show Password'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO-ORBIT-PASSWORD'), findsOneWidget);

      await tester.tap(find.byTooltip('Hide Password'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO-ORBIT-PASSWORD'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Your vault'), findsOneWidget);
    },
  );

  testWidgets('New item selects a type and explains the preview limitation', (
    tester,
  ) async {
    await _startPreview(tester);
    await tester.tap(find.text('New item'));
    await tester.pumpAndSettle();

    expect(find.text('Choose an item type'), findsOneWidget);
    for (final type in VaultItemType.values) {
      expect(find.text(type.label), findsOneWidget);
      expect(find.byIcon(type.icon), findsOneWidget);
    }
    await tester.tap(find.text('Payment card'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Payment card selected.'), findsOneWidget);
    expect(
      find.textContaining('creation and editing are unavailable'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Settings switches Light, Dark and System in memory', (
    tester,
  ) async {
    final dispatcher = tester.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await _startPreview(tester);
    await _selectTab(tester, 'Settings');

    for (final (label, mode, brightness) in [
      ('Light', ThemeMode.light, Brightness.light),
      ('Dark', ThemeMode.dark, Brightness.dark),
      ('System', ThemeMode.system, Brightness.dark),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        mode,
      );
      expect(_activeTheme(tester).brightness, brightness);
    }
    await _selectTab(tester, 'Home');
    expect(_activeTheme(tester).brightness, Brightness.dark);
  });

  testWidgets('Compact mobile navigation and screens fit at 200% text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _startPreview(tester);
    expect(tester.takeException(), isNull);

    await _scrollTo(tester, find.text('Orbit Studio'));
    await tester.tap(find.text('Orbit Studio'));
    await tester.pumpAndSettle();
    expect(find.text('Item details'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('New item'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an item type'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();

    for (final tab in ['Items', 'Generator', 'Settings', 'Home']) {
      await _selectTab(tester, tab);
      expect(tester.takeException(), isNull);
    }
    await _scrollTo(tester, find.text('Identities'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Standard mobile layout supports scrolling through settings', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _startPreview(tester);
    await _selectTab(tester, 'Settings');
    await _scrollTo(tester, find.text('About Arx'));
    expect(find.text('About Arx').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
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
      expect(_activeTheme(tester).useMaterial3, isTrue);
      expect(_activeTheme(tester).brightness, Brightness.light);

      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(_activeTheme(tester).brightness, Brightness.dark);
    });
  }

  test(
    'Theme foregrounds, input borders and indicators meet contrast targets',
    () {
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
            expect(
              _contrast(foreground, background),
              greaterThanOrEqualTo(4.5),
            );
          }
          expect(
            _contrast(colors.outline, background),
            greaterThanOrEqualTo(3),
          );
        }
        expect(
          _contrast(colors.onPrimary, colors.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.onPrimaryContainer, colors.primaryContainer),
          greaterThanOrEqualTo(4.5),
        );
      }
    },
  );
}

Future<void> _startPreview(WidgetTester tester) async {
  preview.main();
  await tester.pumpAndSettle();
}

Future<void> _selectTab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(NavigationDestination, label));
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  final verticalScroll = find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  );
  await tester.scrollUntilVisible(target, 160, scrollable: verticalScroll);
  await tester.pumpAndSettle();
}

ThemeData _activeTheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold)));

double _contrast(Color first, Color second) {
  final luminances = [first.computeLuminance(), second.computeLuminance()]
    ..sort();
  return (luminances.last + 0.05) / (luminances.first + 0.05);
}
