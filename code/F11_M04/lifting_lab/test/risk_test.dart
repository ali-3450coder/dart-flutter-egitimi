import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifting_lab/main.dart';

void main() {
  testWidgets('UI sınırları ve sahibin doğrudan out-of-range olay savunması', (
    tester,
  ) async {
    await tester.pumpWidget(const LiftingApp());
    final increase = find.byKey(const ValueKey('increase'));
    final decrease = find.byKey(const ValueKey('decrease'));
    expect(tester.widget<FilledButton>(decrease).onPressed, isNull);
    for (int i = 0; i < 5; i++) {
      await tester.tap(increase);
      await tester.pump();
    }
    expect(find.text('Editör adedi: 5'), findsOneWidget);
    expect(find.text('Özet: 5 bilet / 100 TL'), findsOneWidget);
    expect(tester.widget<FilledButton>(increase).onPressed, isNull);
    final editor = tester.widget<QuantityEditor>(find.byType(QuantityEditor));
    editor.onQuantityChanged(6);
    editor.onQuantityChanged(-1);
    editor.onQuantityChanged(5);
    await tester.pump();
    expect(find.text('Özet: 5 bilet / 100 TL'), findsOneWidget);
    for (int i = 0; i < 5; i++) {
      await tester.tap(decrease);
      await tester.pump();
    }
    expect(find.text('Özet: 0 bilet / 0 TL'), findsOneWidget);
    expect(tester.widget<FilledButton>(decrease).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'aynı child State yeni prop alır; yerel ayrıntı ortak veriyi değiştirmez',
    (tester) async {
      int requested = -1;
      Widget host(int quantity) => MaterialApp(
        home: Scaffold(
          body: QuantityEditor(
            quantity: quantity,
            onQuantityChanged: (next) => requested = next,
          ),
        ),
      );
      await tester.pumpWidget(host(2));
      final oldState = tester.state(find.byType(QuantityEditor));
      await tester.tap(find.byKey(const ValueKey('details')));
      await tester.pump();
      expect(requested, -1);
      await tester.pumpWidget(host(4));
      expect(tester.state(find.byType(QuantityEditor)), same(oldState));
      expect(find.text('Editör adedi: 4'), findsOneWidget);
      expect(find.text('Bilet 20 TL; adet aralığı 0–5.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('decrease')));
      expect(requested, 3);
      expect(find.text('Editör adedi: 4'), findsOneWidget);
    },
  );

  testWidgets(
    'child remount ortak adedi korur ve yalnız yerel ayrıntıyı sıfırlar',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 700);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const LiftingApp());
      final increase = find.byKey(const ValueKey('increase'));
      await tester.tap(increase);
      await tester.pump();
      await tester.tap(increase);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('details')));
      await tester.pump();
      final oldState = tester.state(find.byType(QuantityEditor));
      await tester.tap(find.byKey(const ValueKey('toggle')));
      await tester.pump();
      expect(find.byType(QuantityEditor), findsNothing);
      expect(find.text('Özet: 2 bilet / 40 TL'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('toggle')));
      await tester.pump();
      expect(tester.state(find.byType(QuantityEditor)), isNot(same(oldState)));
      expect(find.text('Editör adedi: 2'), findsOneWidget);
      expect(find.text('Bilet 20 TL; adet aralığı 0–5.'), findsNothing);
      tester.view.physicalSize = const Size(1000, 700);
      await tester.pumpAndSettle();
      expect(find.text('Özet: 2 bilet / 40 TL'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
      debugPrint(
        'LIFTING RISK: bounds; sibling sync; parent reset; local isolation; child remount',
      );
    },
  );
}
