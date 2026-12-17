import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../../shared/widgets/grouped_surface.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppPage(
      children: [
        Text('Settings', style: text.headlineSmall),
        const SizedBox(height: AppSpacing.large),
        Text('Appearance', style: text.titleLarge),
        const SizedBox(height: AppSpacing.small),
        RadioGroup<ThemeMode>(
          groupValue: themeMode,
          onChanged: (mode) {
            if (mode != null) onThemeChanged(mode);
          },
          child: const GroupedSurface(
            children: [
              RadioListTile(
                value: ThemeMode.system,
                title: Text('System'),
                secondary: Icon(Icons.brightness_auto_outlined),
              ),
              RadioListTile(
                value: ThemeMode.light,
                title: Text('Light'),
                secondary: Icon(Icons.light_mode_outlined),
              ),
              RadioListTile(
                value: ThemeMode.dark,
                title: Text('Dark'),
                secondary: Icon(Icons.dark_mode_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        const GroupedSurface(
          children: [
            ListTile(
              leading: Icon(Icons.shield_outlined),
              title: Text('Security'),
              subtitle: Text(
                'Security settings are unavailable in this preview.',
              ),
            ),
            ListTile(
              leading: Icon(Icons.settings_backup_restore),
              title: Text('Backup and restore'),
              subtitle: Text(
                'Backups and restoration are unavailable in this preview.',
              ),
            ),
            ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('About Arx'),
              subtitle: Text(
                'A private, offline-first digital vault. This development preview uses fictional data.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
