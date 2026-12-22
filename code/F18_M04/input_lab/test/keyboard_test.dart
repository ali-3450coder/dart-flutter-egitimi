import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:input_lab/main.dart';

void main() {
  testWidgets('Tab ve Enter/Space ile klavyeden sayac kontrolu', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: InputLab()));

    // Henuz odak yok: ilk Tab, FocusTraversalOrder(1) olan "Sayaci artir"a gider.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(find.text('Sayac: 0'), findsOneWidget);

    // Enter, odaklanmis dugmeyi tetikler (fare kullanilmadan).
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('Sayac: 1'), findsOneWidget);

    // Sonraki Tab, FocusTraversalOrder(2) olan "Sayaci sifirla"ya gecer.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    // Space da ayni sekilde odaklanmis dugmeyi tetikler.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('Sayac: 0'), findsOneWidget);
  });
}
