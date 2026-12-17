import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../../shared/widgets/grouped_surface.dart';
import '../vault_item.dart';
import '../widgets/vault_item_icon.dart';

class NewItemScreen extends StatefulWidget {
  const NewItemScreen({super.key});

  @override
  State<NewItemScreen> createState() => _NewItemScreenState();
}

class _NewItemScreenState extends State<NewItemScreen> {
  VaultItemType? _selection;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New item')),
      body: SafeArea(
        child: AppPage(
          children: [
            Text(
              'Choose an item type',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.small),
            Semantics(
              liveRegion: true,
              child: Text(
                _selection == null
                    ? 'Item creation and editing are unavailable in this preview.'
                    : '${_selection!.label} selected. Item creation and editing are unavailable in this preview.',
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            RadioGroup<VaultItemType>(
              groupValue: _selection,
              onChanged: (value) => setState(() => _selection = value),
              child: GroupedSurface(
                children: [
                  for (final type in VaultItemType.values)
                    RadioListTile(
                      value: type,
                      title: Text(type.label),
                      secondary: VaultItemIcon(type: type),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
