import 'package:flutter/material.dart';

import 'app/arx_app.dart';
import 'preview/vault_preview_screen.dart';

void main() {
  runApp(
    const ArxApp(
      title: 'Arx – Development preview',
      home: VaultPreviewScreen(),
    ),
  );
}
