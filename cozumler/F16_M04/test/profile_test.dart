import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile_lab/main.dart';

void main() {
  test('budget_depends_on_refresh_rate', () {
    const sixteen = Duration(milliseconds: 16);
    expect(overBudget(sixteen, 60), isFalse);
    expect(overBudget(sixteen, 120), isTrue);
    expect(overBudget(const Duration(microseconds: 16667), 60), isTrue);
  });

  testWidgets('baseline_runs_work', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(home: ProfilePage(simulateWork: () => calls++)),
    );
    await tester.tap(find.text('Yavaş koşu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, greaterThan(0));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Tamamlandı: baseline'), findsOneWidget);
  });

  testWidgets('optimized_skips_expensive_work', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(home: ProfilePage(simulateWork: () => calls++)),
    );
    await tester.tap(find.text('Hafif koşu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, 0);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Tamamlandı: optimized'), findsOneWidget);
  });
}
