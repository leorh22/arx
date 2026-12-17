import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../vault_item.dart';

class VaultItemIcon extends StatelessWidget {
  const VaultItemIcon({super.key, required this.type});

  final VaultItemType type;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: AppTheme.componentRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.small),
        child: Icon(type.icon, color: colors.onPrimaryContainer),
      ),
    );
  }
}
