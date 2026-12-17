import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../../shared/widgets/grouped_surface.dart';

class GeneratorScreen extends StatelessWidget {
  const GeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppPage(
      children: [
        Text('Generator', style: text.headlineSmall),
        const SizedBox(height: AppSpacing.small),
        const Text(
          'Generation is unavailable in this preview. The settings below are examples.',
        ),
        const SizedBox(height: AppSpacing.large),
        Text('Password', style: text.titleLarge),
        const SizedBox(height: AppSpacing.small),
        const GroupedSurface(
          children: [
            ListTile(
              leading: Icon(Icons.straighten),
              title: Text('Length'),
              subtitle: Text('20 characters'),
            ),
            ListTile(
              leading: Icon(Icons.pin_outlined),
              title: Text('Character sets'),
              subtitle: Text('letters, numbers, and symbols'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.large),
        Text('Passphrase', style: text.titleLarge),
        const SizedBox(height: AppSpacing.small),
        const GroupedSurface(
          children: [
            ListTile(
              leading: Icon(Icons.text_fields),
              title: Text('Word count'),
              subtitle: Text('5 words'),
            ),
            ListTile(
              leading: Icon(Icons.horizontal_rule),
              title: Text('Word separator'),
              subtitle: Text('hyphen'),
            ),
          ],
        ),
      ],
    );
  }
}
