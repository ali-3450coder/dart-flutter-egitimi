import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widget_lab/main.dart';

void main() {
  testWidgets('risk: sürekli animasyon settle timeout üretir', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: CircularProgressIndicator())),
    );
    FlutterError? timeoutError;
    try {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 10),
        EnginePhase.sendSemanticsUpdate,
        const Duration(milliseconds: 50),
      );
    } on FlutterError catch (error) {
      timeoutError = error;
    }
    expect(timeoutError, isNotNull);
    expect(timeoutError!.message, contains('pumpAndSettle timed out'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('risk: pending filtre sonucu unmount sonrası setState yapmaz', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogPage()));
    await tester.tap(find.byKey(const ValueKey('apply')));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });
}
