import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_lab/main.dart';

void main() {
  testWidgets('geniş yerleşim dar alana geçer;2x RTL taşmaz', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 700);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AdaptiveApp());
    expect(find.text('Yan yana'), findsOneWidget);
    final info = find.byKey(const ValueKey('info'));
    final action = find.byKey(const ValueKey('action'));
    expect(tester.getTopLeft(info).dy, tester.getTopLeft(action).dy);
    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();
    expect(find.text('Alt alta'), findsOneWidget);
    expect(
      tester.getTopLeft(action).dy,
      greaterThan(tester.getBottomLeft(info).dy),
    );
    await tester.tap(find.text('Yazı 2x'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RTL yön'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(AdaptiveBoard));
    expect(MediaQuery.textScalerOf(context).scale(14), 28);
    expect(Directionality.of(context), TextDirection.rtl);
    final button = find.byKey(const ValueKey('activate'));
    await tester.ensureVisible(button);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dokunma ve odaklı Enter aynı işi yapar', (tester) async {
    await tester.pumpWidget(const AdaptiveApp());
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('activate'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('İşlem sayısı: 1'), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('İşlem sayısı: 2'), findsOneWidget);
  });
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
}
