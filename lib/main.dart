import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';

void main() {
  runApp(const PasswordVaultApp());
}

class PasswordVaultApp extends StatelessWidget {
  const PasswordVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arx',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(useMaterial3: true),

      home: const HomeScreen(),
    );
  }
}
