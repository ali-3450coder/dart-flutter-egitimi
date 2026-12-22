import 'package:fieldlab_view/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Dar, geniş, klavye ve Semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(const MaterialApp(home: NotebookView()));
      expect(find.byKey(const Key('narrow')), findsOneWidget);
      expect(find.byKey(const Key('wide')), findsNothing);
      expect(find.bySemanticsLabel('Kaydet'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final title = find.byType(TextField);
      expect(
        tester.widget<TextField>(title).decoration?.labelText,
        'Kayıt başlığı',
      );
      await tester.enterText(title, 'Ölçüm');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      final status = find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == 'Ölçüm',
      );
      expect(status, findsOneWidget);
      expect(
        tester
            .getSemantics(status)
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      tester.view.physicalSize = const Size(900, 640);
      await tester.pump();
      expect(find.byKey(const Key('wide')), findsOneWidget);
      expect(find.byKey(const Key('narrow')), findsNothing);
      expect(find.text('Deney kanıtı: Ölçüm'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Kırılma noktası sınırı ve boş başlık reddi', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    tester.view.physicalSize = const Size(599, 640);
    await tester.pumpWidget(const MaterialApp(home: NotebookView()));
    expect(
      find.byKey(const Key('narrow')),
      findsOneWidget,
      reason: '599 mantıksal piksel kırılma noktasının altındadır.',
    );

    tester.view.physicalSize = const Size(600, 640);
    await tester.pump();
    expect(
      find.byKey(const Key('wide')),
      findsOneWidget,
      reason: '600 mantıksal piksel kırılma noktasına dahildir (>=).',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Kaydet'));
    await tester.pump();
    expect(find.text('Başlık gerekli.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
