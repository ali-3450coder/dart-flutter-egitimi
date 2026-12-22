import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:debug_lab/main.dart';

void main() {
  testWidgets('artırma ve başlangıç etiketi', (tester) async {
    await tester.pumpWidget(const DebugApp());
    expect(find.text('Sayaç: 0'), findsOneWidget);
    expect(find.text('Başlangıç: 10'), findsOneWidget);
    await tester.tap(find.text('Artır'));
    await tester.pump();
    expect(find.text('Sayaç: 1'), findsOneWidget);
    await tester.tap(find.text('Artır'));
    await tester.pump();
    expect(find.text('Sayaç: 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kaldırma laboratuvar referansını temizler', (tester) async {
    await tester.pumpWidget(const DebugApp());
    expect(debugPanel, isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(debugPanel, isNull);
    expect(tester.takeException(), isNull);
  });
}
