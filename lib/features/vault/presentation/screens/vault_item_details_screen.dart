import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../../shared/widgets/grouped_surface.dart';
import '../vault_item.dart';
import '../widgets/vault_field_tile.dart';
import '../widgets/vault_item_icon.dart';

class VaultItemDetailsScreen extends StatelessWidget {
  const VaultItemDetailsScreen({super.key, required this.item, this.status});

  final VaultItem item;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: SafeArea(
        child: AppPage(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: VaultItemIcon(type: item.type),
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(item.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.small),
            Text(item.type.label, style: theme.textTheme.bodyLarge),
            if (status case final text?)
              Text(text, style: theme.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.large),
            GroupedSurface(
              children: [
                for (final field in item.fields) VaultFieldTile(field: field),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
