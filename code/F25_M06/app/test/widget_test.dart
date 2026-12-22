import 'dart:io';

import 'package:fieldlab_p2/main.dart';
import 'package:fieldlab_p2/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore extends NotebookStore {
  MemoryStore() : super(File('unused'), 'unused');
  final _rows = <Object?>[];

  @override
  Future<Map<String, dynamic>> send(String action, [Object? data]) async {
    if (action == 'add') _rows.add(data);
    return {
      'version': 2,
      'entries': [..._rows],
      'evidence': [],
    };
  }
}

void main() {
  testWidgets('Dar ve geniş ekran, klavyeyle kayıt ve canlı durum', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.view.physicalSize = const Size(360, 750);
      await tester.pumpWidget(
        MaterialApp(
          home: NotebookScreen(store: MemoryStore(), backup: File('unused')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('narrow')), findsOneWidget);
      expect(find.bySemanticsLabel('Kaydet'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Yeni deney');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final status = find.text('Kayıt eklendi.');
      expect(status, findsOneWidget);
      expect(
        tester
            .getSemantics(status)
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      expect(find.widgetWithText(ListTile, 'Yeni deney'), findsOneWidget);
      tester.view.physicalSize = const Size(900, 750);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wide')), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
