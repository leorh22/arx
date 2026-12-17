import 'package:flutter/material.dart';

import '../app/theme/app_spacing.dart';
import '../features/vault/presentation/widgets/password_card.dart';
import 'fictional_vault_items.dart';

class VaultPreviewScreen extends StatefulWidget {
  const VaultPreviewScreen({super.key});

  @override
  State<VaultPreviewScreen> createState() => _VaultPreviewScreenState();
}

class _VaultPreviewScreenState extends State<VaultPreviewScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleItems = fictionalVaultItems.where(
      (item) =>
          item.title.toLowerCase().contains(_query) ||
          item.username.toLowerCase().contains(_query),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Arx')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.medium),
              children: [
                Text(
                  'Development preview · Fictional data',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                Text('My Password Vault', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.large),
                TextField(
                  onChanged: (value) => setState(() {
                    _query = value.trim().toLowerCase();
                  }),
                  decoration: const InputDecoration(
                    labelText: 'Search passwords',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: AppSpacing.extraLarge),
                Text('Favorites', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.small),
                if (visibleItems.isEmpty)
                  Text(
                    'No matching items.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                for (final item in visibleItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.small),
                    child: PasswordCard(
                      title: item.title,
                      username: item.username,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
