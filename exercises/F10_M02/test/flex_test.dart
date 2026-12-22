import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flex_lab/axis_lab.dart';
import 'package:flex_lab/main.dart';

void main() {
  testWidgets('Row kalan alanı paylaştırır ve loose boşluk bırakır', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(width: 300, height: 120, child: RowPanel()),
        ),
      ),
    );
    final fixed = find.byKey(const ValueKey('fixed'));
    final expanded = find.byKey(const ValueKey('expanded'));
    final flexible = find.byKey(const ValueKey('flexible'));
    expect(tester.getSize(fixed), const Size(60, 120));
    expect(tester.getSize(expanded), const Size(160, 120));
    expect(tester.getSize(flexible), const Size(40, 120));
    expect(tester.getTopLeft(flexible).dx - tester.getTopLeft(fixed).dx, 220);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kullanıcı tight seçince ayrılan pay dolar', (tester) async {
    await tester.pumpWidget(const FlexApp());
    final flexible = find.byKey(const ValueKey('flexible'));
    expect(tester.getSize(flexible).width, 40);
    await tester.tap(find.text('Payı değiştir'));
    await tester.pump();
    expect(find.text('Sıkı pay'), findsOneWidget);
    expect(tester.getSize(flexible), const Size(80, 120));
    expect(
      tester.getSize(find.byKey(const ValueKey('expanded'))),
      const Size(160, 120),
    );
    await tester.tap(find.text('Payı değiştir'));
    await tester.pump();
    expect(tester.getSize(flexible).width, 40);
    expect(tester.takeException(), isNull);
  });

  for (final axis in Axis.values) {
    testWidgets('Flex ana ekseni $axis', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: 180,
              child: AxisPanel(axis: axis),
            ),
          ),
        ),
      );
      final first = find.byKey(const ValueKey('first'));
      final second = find.byKey(const ValueKey('second'));
      expect(
        tester.getSize(first),
        axis == Axis.horizontal ? const Size(100, 180) : const Size(300, 60),
      );
      expect(
        tester.getSize(second),
        axis == Axis.horizontal ? const Size(200, 180) : const Size(300, 120),
      );
      expect(
        tester.getTopLeft(second) - tester.getTopLeft(first),
        axis == Axis.horizontal ? const Offset(100, 0) : const Offset(0, 60),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sonlu yükseklik Column flex payını tanımlar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: NestedColumn(bounded: true)),
    );
    expect(tester.getSize(find.byKey(const ValueKey('vertical'))).height, 150);
    expect(tester.takeException(), isNull);
  });

  for (final compact in [false, true]) {
    testWidgets('mainAxisSize ve kalan boşluk compact=$compact', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Row(
                key: const ValueKey('row'),
                mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SizedBox(key: ValueKey('small'), width: 40, height: 20),
                  SizedBox(key: ValueKey('large'), width: 60, height: 40),
                ],
              ),
            ),
          ),
        ),
      );
      final row = find.byKey(const ValueKey('row'));
      final small = find.byKey(const ValueKey('small'));
      final large = find.byKey(const ValueKey('large'));
      expect(tester.getSize(row), Size(compact ? 100 : 300, 40));
      expect(
        tester.getTopLeft(large) - tester.getTopLeft(small),
        Offset(compact ? 40 : 240, 0),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
