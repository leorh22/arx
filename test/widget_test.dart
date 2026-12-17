import 'package:arx/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Home screen displays its current sections', (tester) async {
    await tester.pumpWidget(const PasswordVaultApp());
    expect(find.text('My Password Vault'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Buscar contraseñas'), findsOneWidget);
    expect(find.text('Favoritos'), findsOneWidget);
  });

  testWidgets('Home screen displays the sample password card', (tester) async {
    await tester.pumpWidget(const PasswordVaultApp());
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('leo@example.com'), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });
}
