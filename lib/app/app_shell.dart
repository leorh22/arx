import 'package:flutter/material.dart';

import 'theme/app_spacing.dart';
import 'theme/app_theme.dart';

enum AppDestination { home, items, generator, settings }

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.destination,
    required this.onDestinationSelected,
    required this.home,
    required this.items,
    required this.generator,
    required this.settings,
    this.status,
    this.floatingActionButton,
  });

  final AppDestination destination;
  final ValueChanged<AppDestination> onDestinationSelected;
  final Widget home;
  final Widget items;
  final Widget generator;
  final Widget settings;
  final String? status;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelHeight = MediaQuery.textScalerOf(context).scale(14);
    final pages = [home, items, generator, settings];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48 + labelHeight,
        title: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: AppTheme.componentRadius,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.small),
                child: Icon(Icons.shield_outlined, color: colors.onPrimary),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            const Text('Arx'),
            if (status case final text?) ...[
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Text(
                  text,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: destination.index,
          children: [
            for (var index = 0; index < pages.length; index++)
              ExcludeFocus(
                excluding: index != destination.index,
                child: pages[index],
              ),
          ],
        ),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: destination.index,
        onDestinationSelected: (index) {
          FocusManager.instance.primaryFocus?.unfocus();
          onDestinationSelected(AppDestination.values[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Items',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Generator',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
