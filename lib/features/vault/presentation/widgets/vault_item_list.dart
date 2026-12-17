import 'package:flutter/material.dart';

import '../../../../shared/widgets/grouped_surface.dart';
import '../vault_item.dart';
import 'vault_item_icon.dart';

class VaultItemList extends StatelessWidget {
  const VaultItemList({
    super.key,
    required this.items,
    required this.onItemSelected,
  });

  final Iterable<VaultItem> items;
  final ValueChanged<VaultItem> onItemSelected;

  @override
  Widget build(BuildContext context) {
    return GroupedSurface(
      children: [
        for (final item in items)
          ListTile(
            leading: VaultItemIcon(type: item.type),
            title: Text(item.title),
            subtitle: Text(item.subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onItemSelected(item),
          ),
      ],
    );
  }
}
