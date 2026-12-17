import '../features/vault/presentation/vault_item.dart';

const fictionalVaultItems = [
  VaultItem(
    title: 'Orbit Studio',
    subtitle: 'alex@orbit.example',
    type: VaultItemType.login,
    isFavorite: true,
    fields: [
      VaultField('Username', 'alex@orbit.example'),
      VaultField('Website', 'https://orbit.example'),
      VaultField('Password', 'DEMO-ORBIT-PASSWORD', isSensitive: true),
    ],
  ),
  VaultItem(
    title: 'Juniper Notes',
    subtitle: 'Project ideas',
    type: VaultItemType.secureNote,
    isFavorite: true,
    fields: [
      VaultField(
        'Note',
        'Sketch a paper telescope for the fictional Orbit exhibition.',
        isSensitive: true,
      ),
    ],
  ),
  VaultItem(
    title: 'Atlas Card',
    subtitle: 'Fictional card · ending in 0000',
    type: VaultItemType.paymentCard,
    isFavorite: true,
    fields: [
      VaultField('Cardholder', 'Alex Example'),
      VaultField('Card number', '0000 0000 0000 0000', isSensitive: true),
      VaultField('Security code', 'DEMO', isSensitive: true),
    ],
  ),
  VaultItem(
    title: 'Alex Example',
    subtitle: 'Demo profile',
    type: VaultItemType.identity,
    fields: [
      VaultField('Full name', 'Alex Example'),
      VaultField('Email', 'alex@profile.example'),
      VaultField('Address', '1 Fictional Way, Example City', isSensitive: true),
    ],
  ),
  VaultItem(
    title: 'Pine Library',
    subtitle: 'reader@pine.example',
    type: VaultItemType.login,
    fields: [
      VaultField('Username', 'reader@pine.example'),
      VaultField('Password', 'DEMO-PINE-PASSWORD', isSensitive: true),
    ],
  ),
  VaultItem(
    title: 'Weekend Checklist',
    subtitle: 'Personal checklist',
    type: VaultItemType.secureNote,
    fields: [
      VaultField(
        'Note',
        'Return the imaginary library books.',
        isSensitive: true,
      ),
    ],
  ),
];
