import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

class GroupedSurface extends StatelessWidget {
  const GroupedSurface({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                indent: AppSpacing.medium,
                endIndent: AppSpacing.medium,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            children[index],
          ],
        ],
      ),
    );
  }
}
