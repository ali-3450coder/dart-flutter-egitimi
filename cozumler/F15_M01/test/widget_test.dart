import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_lab/main.dart';

void main() {
  testWidgets('widget: panel veriyi gösterir ve callback çağırır', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookingPanel(
            count: 3,
            message: 'Deneme',
            onReserve: () => calls++,
          ),
        ),
      ),
    );
    expect(find.text('Kayıt: 3'), findsOneWidget);
    expect(find.text('Deneme'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reserve')));
    expect(calls, 1);
    // Panel kendi sayısını değiştirmez; yeni veri üst sahibinden gelir.
    expect(find.text('Kayıt: 3'), findsOneWidget);
  });
}
