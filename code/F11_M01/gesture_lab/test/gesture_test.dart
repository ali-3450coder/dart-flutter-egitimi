import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesture_lab/main.dart';

void main() {
  testWidgets('build eylem yapmaz; tap ve uzun basma ayrıdır', (tester) async {
    await tester.pumpWidget(const GestureApp());
    expect(find.text('İşlem: 0'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('card')));
    await tester.pumpAndSettle();
    expect(find.text('İşlem: 1'), findsOneWidget);
    expect(find.text('Kart odakta'), findsOneWidget);
    await tester.longPress(find.byKey(const ValueKey('card')));
    await tester.pumpAndSettle();
    expect(find.text('İnceleme: 1'), findsOneWidget);
    expect(find.text('İşlem: 1'), findsOneWidget);
  });

  testWidgets('odak kaybı Tab ile olur; geri istek ve tuşlar onarır', (
    tester,
  ) async {
    await tester.pumpWidget(const GestureApp());
    await tester.tap(find.byKey(const ValueKey('recover')));
    await tester.pumpAndSettle();
    expect(find.text('Kart odakta'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('İşlem: 2'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Kart odakta değil'), findsOneWidget);
    expect(find.text('İşlem: 2'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Kart odakta'), findsOneWidget);
    expect(find.text('İşlem: 2'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('İşlem: 3'), findsOneWidget);
  });
}
