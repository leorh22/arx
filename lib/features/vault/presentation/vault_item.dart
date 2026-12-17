import 'package:flutter/material.dart';

enum VaultItemType {
  login('Login', 'Logins', Icons.key_outlined),
  paymentCard('Payment card', 'Payment cards', Icons.credit_card_outlined),
  secureNote('Secure note', 'Secure notes', Icons.sticky_note_2_outlined),
  identity('Identity', 'Identities', Icons.badge_outlined);

  const VaultItemType(this.label, this.category, this.icon);

  final String label;
  final String category;
  final IconData icon;
}

class VaultItem {
  const VaultItem({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.fields,
    this.isFavorite = false,
  });

  final String title;
  final String subtitle;
  final VaultItemType type;
  final List<VaultField> fields;
  final bool isFavorite;

  bool matches(String query) {
    final term = query.trim().toLowerCase();
    return title.toLowerCase().contains(term) ||
        subtitle.toLowerCase().contains(term) ||
        type.label.toLowerCase().contains(term) ||
        type.category.toLowerCase().contains(term) ||
        fields.any(
          (field) =>
              !field.isSensitive && field.value.toLowerCase().contains(term),
        );
  }
}

class VaultField {
  const VaultField(this.label, this.value, {this.isSensitive = false});

  final String label;
  final String value;
  final bool isSensitive;
}
