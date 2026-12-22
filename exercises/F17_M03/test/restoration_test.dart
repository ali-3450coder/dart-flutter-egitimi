import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restoration_lab/main.dart';

void main() {
  testWidgets('taslak geri gelir, oturum sıfırlanır', (tester) async {
    await tester.pumpWidget(const RestorationLab());
    expect(find.text('Taslak adedi: 0'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Bir adet ekle'));
    await tester.pumpAndSettle();

    expect(find.text('Taslak adedi: 1'), findsOneWidget);
    expect(find.text('Oturum adedi: 1'), findsOneWidget);

    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.text('Taslak adedi: 1'), findsOneWidget);
    expect(find.text('Oturum adedi: 0'), findsOneWidget);
  });

  testWidgets('inceleme secimi geri gelir', (tester) async {
    await tester.pumpWidget(const RestorationLab());
    final reviewToggle = find.byType(SwitchListTile);
    expect(tester.widget<SwitchListTile>(reviewToggle).value, isFalse);
    await tester.tap(reviewToggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(reviewToggle).value, isTrue);

    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(reviewToggle).value, isTrue);
  });
}
