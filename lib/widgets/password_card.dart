import 'package:flutter/material.dart';

class PasswordCard extends StatelessWidget {
  const PasswordCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.lock),
        title: const Text('GitHub'),
        subtitle: const Text('leo@example.com'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
