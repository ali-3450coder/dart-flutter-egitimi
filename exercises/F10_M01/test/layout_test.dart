import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layout_lab/main.dart';

void main() {
  for (final width in [200.0, 800.0]) {
    testWidgets('gevşek parent genişlik=$width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 600);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const LayoutApp());
      final panel = find.byKey(const ValueKey('panel'));
      final expectedWidth = width < 240 ? width : 240.0;
      expect(tester.getSize(panel), Size(expectedWidth, 80));
      expect(
        tester.getTopLeft(panel),
        Offset((width - expectedWidth) / 2, 260),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sıkı parent ek sınırı bastırır', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LayoutApp(tight: true));
    final panel = find.byKey(const ValueKey('panel'));
    expect(tester.getSize(panel), const Size(800, 600));
    expect(tester.getTopLeft(panel), Offset.zero);
    expect(tester.takeException(), isNull);
  });

  test('geçersiz aralık reddedilir', () {
    expect(
      () => const BoxConstraints(
        minWidth: 300,
        maxWidth: 200,
      ).debugAssertIsValid(),
      throwsAssertionError,
    );
  });
}
