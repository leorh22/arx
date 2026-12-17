import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/app_page.dart';
import '../vault_item.dart';
import '../widgets/vault_item_list.dart';
import '../widgets/vault_search_field.dart';

class VaultItemsScreen extends StatefulWidget {
  const VaultItemsScreen({
    super.key,
    required this.items,
    required this.onItemSelected,
    this.initialCategory,
    this.initialFavoritesOnly = false,
  });

  final List<VaultItem> items;
  final ValueChanged<VaultItem> onItemSelected;
  final VaultItemType? initialCategory;
  final bool initialFavoritesOnly;

  @override
  State<VaultItemsScreen> createState() => _VaultItemsScreenState();
}

class _VaultItemsScreenState extends State<VaultItemsScreen> {
  final _search = TextEditingController();
  late VaultItemType? _category = widget.initialCategory;
  late bool _favoritesOnly = widget.initialFavoritesOnly;
  bool _ascending = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _search.clear();
      _category = null;
      _favoritesOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems =
        widget.items
            .where(
              (item) =>
                  (_category == null || item.type == _category) &&
                  (!_favoritesOnly || item.isFavorite) &&
                  item.matches(_search.text),
            )
            .toList()
          ..sort((first, second) {
            final order = first.title.toLowerCase().compareTo(
              second.title.toLowerCase(),
            );
            return _ascending ? order : -order;
          });
    final text = Theme.of(context).textTheme;
    return AppPage(
      children: [
        Text('All items', style: text.headlineSmall),
        const SizedBox(height: AppSpacing.medium),
        VaultSearchField(query: _search, onChanged: (_) => setState(() {})),
        const SizedBox(height: AppSpacing.small),
        Wrap(
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MenuAnchor(
              menuChildren: [
                MenuItemButton(
                  onPressed: () => setState(() => _category = null),
                  child: const Text('All categories'),
                ),
                for (final type in VaultItemType.values)
                  MenuItemButton(
                    leadingIcon: Icon(type.icon),
                    onPressed: () => setState(() => _category = type),
                    child: Text(type.category),
                  ),
              ],
              builder: (context, controller, child) => OutlinedButton(
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                child: Text(_category?.category ?? 'All categories'),
              ),
            ),
            FilterChip(
              label: const Text('Favorites only'),
              selected: _favoritesOnly,
              onSelected: (value) => setState(() => _favoritesOnly = value),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _ascending = !_ascending),
              icon: const Icon(Icons.sort_by_alpha),
              label: Text(_ascending ? 'A–Z' : 'Z–A'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.medium),
        if (visibleItems.isEmpty) ...[
          Text(
            widget.items.isEmpty
                ? 'No items yet.'
                : 'No items match your filters.',
            style: text.titleMedium,
          ),
          if (widget.items.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear filters'),
              ),
            ),
        ] else
          VaultItemList(
            items: visibleItems,
            onItemSelected: widget.onItemSelected,
          ),
      ],
    );
  }
}
