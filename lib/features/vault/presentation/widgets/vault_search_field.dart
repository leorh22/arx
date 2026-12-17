import 'package:flutter/material.dart';

class VaultSearchField extends StatelessWidget {
  const VaultSearchField({
    super.key,
    required this.query,
    required this.onChanged,
    this.placeholder = 'Search items',
  });

  final TextEditingController query;
  final ValueChanged<String> onChanged;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: placeholder,
      child: TextField(
        controller: query,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: placeholder,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: query.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    query.clear();
                    onChanged('');
                  },
                  icon: const Icon(Icons.close),
                ),
        ),
      ),
    );
  }
}
