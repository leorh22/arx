import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

class ArxApp extends StatelessWidget {
  const ArxApp({
    super.key,
    required this.title,
    required this.home,
    this.themeMode = ThemeMode.system,
  });

  final String title;
  final Widget home;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: home,
    );
  }
}
