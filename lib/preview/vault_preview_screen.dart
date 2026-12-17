import 'package:flutter/material.dart';

import '../app/app_shell.dart';
import '../app/arx_app.dart';
import '../features/generator/presentation/screens/generator_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/vault/presentation/screens/new_item_screen.dart';
import '../features/vault/presentation/screens/vault_home_screen.dart';
import '../features/vault/presentation/screens/vault_item_details_screen.dart';
import '../features/vault/presentation/screens/vault_items_screen.dart';
import '../features/vault/presentation/vault_item.dart';
import 'fictional_vault_items.dart';

class ArxPreviewApp extends StatefulWidget {
  const ArxPreviewApp({super.key});

  @override
  State<ArxPreviewApp> createState() => _ArxPreviewAppState();
}

class _ArxPreviewAppState extends State<ArxPreviewApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return ArxApp(
      title: 'Arx – Development preview',
      themeMode: _themeMode,
      home: _VaultPreviewScreen(
        themeMode: _themeMode,
        onThemeChanged: (mode) => setState(() => _themeMode = mode),
      ),
    );
  }
}

class _VaultPreviewScreen extends StatefulWidget {
  const _VaultPreviewScreen({
    required this.themeMode,
    required this.onThemeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<_VaultPreviewScreen> createState() => _VaultPreviewScreenState();
}

class _VaultPreviewScreenState extends State<_VaultPreviewScreen> {
  AppDestination _destination = AppDestination.home;
  int _browseRequest = 0;
  VaultItemType? _initialCategory;
  bool _initialFavoritesOnly = false;

  void _browseItems({VaultItemType? category, bool favoritesOnly = false}) {
    setState(() {
      _browseRequest++;
      _initialCategory = category;
      _initialFavoritesOnly = favoritesOnly;
      _destination = AppDestination.items;
    });
  }

  void _openItem(VaultItem item) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VaultItemDetailsScreen(
          item: item,
          status: 'Fictional preview item',
        ),
      ),
    );
  }

  void _openNewItem() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const NewItemScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destination: _destination,
      onDestinationSelected: (destination) =>
          setState(() => _destination = destination),
      status: 'Development preview',
      floatingActionButton: _destination == AppDestination.home
          ? FloatingActionButton.extended(
              onPressed: _openNewItem,
              icon: const Icon(Icons.add),
              label: const Text('New item'),
            )
          : null,
      home: VaultHomeScreen(
        items: fictionalVaultItems,
        onItemSelected: _openItem,
        onFavoritesSelected: () => _browseItems(favoritesOnly: true),
        onCategorySelected: (category) => _browseItems(category: category),
      ),
      items: VaultItemsScreen(
        key: ValueKey(_browseRequest),
        items: fictionalVaultItems,
        initialCategory: _initialCategory,
        initialFavoritesOnly: _initialFavoritesOnly,
        onItemSelected: _openItem,
      ),
      generator: const GeneratorScreen(),
      settings: SettingsScreen(
        themeMode: widget.themeMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    );
  }
}
