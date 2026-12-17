import 'package:flutter/material.dart';

import '../vault_item.dart';

class VaultFieldTile extends StatefulWidget {
  const VaultFieldTile({super.key, required this.field});

  final VaultField field;

  @override
  State<VaultFieldTile> createState() => _VaultFieldTileState();
}

class _VaultFieldTileState extends State<VaultFieldTile> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final hidden = field.isSensitive && !_revealed;
    return ListTile(
      title: Text(field.label),
      subtitle: hidden
          ? Semantics(
              label: 'Hidden',
              excludeSemantics: true,
              child: const Text('••••••••'),
            )
          : Text(field.value),
      trailing: field.isSensitive
          ? IconButton(
              tooltip: _revealed
                  ? 'Hide ${field.label}'
                  : 'Show ${field.label}',
              onPressed: () => setState(() => _revealed = !_revealed),
              icon: Icon(
                _revealed
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            )
          : null,
    );
  }
}
