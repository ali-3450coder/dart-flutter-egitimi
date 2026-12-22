import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restoration_lab/main.dart';

void main() {
  testWidgets('bağımsız ödev: üçüncü ders URL önceliği ve sayaç izolasyonu', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const RestorationApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('increment')));
    await tester.pumpAndSettle();
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/lesson/3';
    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.text('Ders 3'), findsOneWidget);
    expect(find.text('Tekrar: 0'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('increment')));
    await tester.pumpAndSettle();
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/';
    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.text('Ders 3'), findsOneWidget);
    expect(find.text('Tekrar: 1'), findsOneWidget);
  });
}
