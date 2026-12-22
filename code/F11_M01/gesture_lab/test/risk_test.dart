import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesture_lab/main.dart';

void main() {
  testWidgets('arena çocuk tap kazanır; opaque üst eylemi zorlamaz', (
    tester,
  ) async {
    int parent = 0;
    int child = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => parent++,
            child: GestureDetector(
              onTap: () => child++,
              child: const SizedBox(
                width: 150,
                height: 100,
                child: Text('İç hedef'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('İç hedef'));
    expect(child, 1);
    expect(parent, 0);
  });

  testWidgets(
    'odak build boyunca korunur; repeat ve ilgisiz tuş işlem yapmaz',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 700);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const GestureApp());
      await tester.tap(find.byKey(const ValueKey('recover')));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pumpAndSettle();
      expect(find.text('İşlem: 1'), findsOneWidget);
      expect(find.text('Kart odakta'), findsOneWidget);
      tester.view.physicalSize = const Size(1000, 700);
      await tester.pumpAndSettle();
      expect(find.text('Kart odakta'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Kart odakta değil'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Kart odakta'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      debugPrint(
        'GESTURE RISK: arena; focus loss and repair; rebuild; disposal',
      );
    },
  );
}
