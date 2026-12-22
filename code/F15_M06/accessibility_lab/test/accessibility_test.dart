import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:accessibility_lab/main.dart';

void main() {
  testWidgets('semantics etiket değer rol ve eylem', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const CounterApp());
      final increment = find.byKey(const ValueKey('increment'));
      expect(
        tester.getSemantics(increment),
        isSemantics(
          label: 'Sayacı artır',
          value: '0',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(increment);
      await tester.pump();
      expect(tester.getSemantics(increment), isSemantics(value: '1'));
    } finally {
      handle.dispose();
    }
  });

  testWidgets('Tab sırası Enter ve Space eylemi', (tester) async {
    await tester.pumpWidget(const CounterApp());
    final increment = find.byKey(const ValueKey('increment'));
    final reset = find.byKey(const ValueKey('reset'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      tester.widget<ElevatedButton>(increment).focusNode!.hasFocus,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('Sayaç: 1'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('Sayaç: 2'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.widget<ElevatedButton>(reset).focusNode!.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('Sayaç: 0'), findsOneWidget);
  });

  testWidgets('dokunma hedefleri ve etiket kılavuzları', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const CounterApp());
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  });

  testWidgets('metin kontrast kılavuzu', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const CounterApp());
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  });
}
