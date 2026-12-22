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

  testWidgets(
    'ardışık iki süreç ölümü taslağı biriktirir, oturumu her seferinde sıfırlar',
    (tester) async {
      await tester.pumpWidget(const RestorationLab());
      await tester.tap(find.widgetWithText(FilledButton, 'Bir adet ekle'));
      await tester.pumpAndSettle();

      // Birinci süreç ölümü: RAM sayacı sıfırlanır, kayıtlı taslak kalır.
      await tester.restartAndRestore();
      await tester.pumpAndSettle();
      expect(find.text('Taslak adedi: 1'), findsOneWidget);
      expect(find.text('Oturum adedi: 0'), findsOneWidget);

      // Yeni süreçte tekrar bir artış yap, sonra ikinci kez öldür.
      await tester.tap(find.widgetWithText(FilledButton, 'Bir adet ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Taslak adedi: 2'), findsOneWidget);
      expect(find.text('Oturum adedi: 1'), findsOneWidget);

      await tester.restartAndRestore();
      await tester.pumpAndSettle();
      // Kalıcı taslak her iki ölüm boyunca birikti; RAM sayacı yine sıfır.
      expect(find.text('Taslak adedi: 2'), findsOneWidget);
      expect(find.text('Oturum adedi: 0'), findsOneWidget);
    },
  );
}
