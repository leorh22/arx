import 'package:flutter/material.dart';

class PasswordCard extends StatelessWidget {
  const PasswordCard({super.key, required this.title, required this.username});

  final String title;
  final String username;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.lock),
        title: Text(title),
        subtitle: Text(username),
      ),
    );
  }
}
