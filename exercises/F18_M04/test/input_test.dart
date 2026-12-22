import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:input_lab/main.dart';

void main() {
  test('dar alanda kontroller dikey', () {
    expect(actionAxis(599), Axis.vertical);
  });

  test('esikte ve genis alanda kontroller yatay', () {
    expect(actionAxis(600), Axis.horizontal);
    expect(actionAxis(1000), Axis.horizontal);
  });

  testWidgets('artirma ve sifirlama ayni sayaci degistirir', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InputLab()));
    expect(find.text('Sayac: 0'), findsOneWidget);
    await tester.tap(find.text('Sayaci artir'));
    await tester.pump();
    expect(find.text('Sayac: 1'), findsOneWidget);
    await tester.tap(find.text('Sayaci sifirla'));
    await tester.pump();
    expect(find.text('Sayac: 0'), findsOneWidget);
  });
}
