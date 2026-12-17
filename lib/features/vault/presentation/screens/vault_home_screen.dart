import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../../shared/widgets/grouped_surface.dart';
import '../vault_item.dart';
import '../widgets/vault_item_icon.dart';
import '../widgets/vault_item_list.dart';
import '../widgets/vault_search_field.dart';

class VaultHomeScreen extends StatefulWidget {
  const VaultHomeScreen({
    super.key,
    required this.items,
    required this.onItemSelected,
    required this.onFavoritesSelected,
    required this.onCategorySelected,
  });

  final List<VaultItem> items;
  final ValueChanged<VaultItem> onItemSelected;
  final VoidCallback onFavoritesSelected;
  final ValueChanged<VaultItemType> onCategorySelected;

  @override
  State<VaultHomeScreen> createState() => _VaultHomeScreenState();
}

class _VaultHomeScreenState extends State<VaultHomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final searching = _search.text.trim().isNotEmpty;
    final matches = widget.items.where((item) => item.matches(_search.text));
    final favorites = widget.items.where((item) => item.isFavorite);
    final counts = <VaultItemType, int>{};
    for (final item in widget.items) {
      counts.update(item.type, (count) => count + 1, ifAbsent: () => 1);
    }

    return AppPage(
      bottomPadding: 96,
      children: [
        Text('Your vault', style: text.headlineSmall),
        const SizedBox(height: AppSpacing.medium),
        VaultSearchField(
          query: _search,
          onChanged: (_) => setState(() {}),
          placeholder: 'Search anything',
        ),
        const SizedBox(height: AppSpacing.large),
        if (searching) ...[
          Text('Search results', style: text.titleLarge),
          const SizedBox(height: AppSpacing.small),
          if (matches.isEmpty)
            const Text('No items match your search.')
          else
            VaultItemList(
              items: matches,
              onItemSelected: widget.onItemSelected,
            ),
        ] else ...[
          Row(
            children: [
              Expanded(child: Text('Favorites', style: text.titleLarge)),
              TextButton(
                onPressed: widget.onFavoritesSelected,
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          if (favorites.isEmpty)
            const Text('No favorites yet.')
          else
            VaultItemList(
              items: favorites,
              onItemSelected: widget.onItemSelected,
            ),
          const SizedBox(height: AppSpacing.large),
          Text('Categories', style: text.titleLarge),
          const SizedBox(height: AppSpacing.small),
          GroupedSurface(
            children: [
              for (final type in VaultItemType.values)
                ListTile(
                  leading: VaultItemIcon(type: type),
                  title: Text(type.category),
                  subtitle: Text(_itemCount(counts[type] ?? 0)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onCategorySelected(type),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

String _itemCount(int count) => count == 1 ? '1 item' : '$count items';
