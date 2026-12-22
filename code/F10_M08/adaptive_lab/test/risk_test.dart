import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_lab/main.dart';

void main() {
  testWidgets('geniş pencere içinde320 yerel bölme alt alta kalır', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(1000, 700),
            padding: EdgeInsets.only(top: 24),
          ),
          child: SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 320,
                child: SingleChildScrollView(
                  child: AdaptiveBoard(
                    count: 0,
                    hovered: false,
                    onPressed: () {},
                    onHover: (value) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Alt alta'), findsOneWidget);
    expect(find.text('Pencere: 1000 / Yerel: 320'), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const ValueKey('info'))).dy, 24);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hover ek bilgi;semantics tap eylemi korunur', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const AdaptiveApp());
      await tester.pumpAndSettle();
      final button = find.byKey(const ValueKey('activate'));
      final data = tester.getSemantics(button).getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
      expect(data.label, contains('İşlemi uygula'));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(0, 0));
      await mouse.moveTo(tester.getCenter(button));
      await tester.pumpAndSettle();
      expect(find.text('İşaretçi düğmede'), findsOneWidget);
      expect(find.text('İşlem sayısı: 0'), findsOneWidget);
      await mouse.moveTo(const Offset(0, 0));
      await tester.pumpAndSettle();
      expect(find.text('İşaretçi dışarıda'), findsOneWidget);
      await mouse.removePointer();
      debugPrint(
        'ADAPTIVE RISK: local constraints; safe inset; semantic action; hover',
      );
    } finally {
      semantics.dispose();
    }
  });
}
