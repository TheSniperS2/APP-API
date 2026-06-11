import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openrouter_ai_app/main.dart';

void main() {
  testWidgets('shows OpenRouter form and changes language', (tester) async {
    await tester.pumpWidget(const OpenRouterApp());

    expect(find.text('OpenRouter IA'), findsOneWidget);
    expect(find.text('API Key de OpenRouter'), findsOneWidget);
    expect(find.text('Pregunta o instrucción'), findsOneWidget);
    expect(find.text('Enviar a IA'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();

    expect(find.text('OpenRouter AI'), findsOneWidget);
    expect(find.text('OpenRouter API Key'), findsOneWidget);
    expect(find.text('Question or instruction'), findsOneWidget);
    expect(find.text('Send to AI'), findsOneWidget);
  });
}
