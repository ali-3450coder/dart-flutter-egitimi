import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scroll_lab/main.dart';

void main() {
  testWidgets('liste son öğeye kayar ve başta hepsini kurmaz', (tester) async {
    await tester.pumpWidget(const ScrollApp());
    expect(find.text('Satır 0'), findsOneWidget);
    expect(find.text('Satır 49'), findsNothing);
    expect(
      tester.getSize(find.byKey(const ValueKey('list'))),
      const Size(320, 300),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('Satır 0'))),
      const Size(320, 50),
    );
    await tester.scrollUntilVisible(find.text('Satır 49'), 250, maxScrolls: 20);
    expect(find.text('Satır 49').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grid iki sütun aralık ve son öğe', (tester) async {
    await tester.pumpWidget(const ScrollApp());
    await tester.tap(find.text('Görünümü değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Izgara'), findsOneWidget);
    final first = find.byKey(const ValueKey('Hücre 0'));
    final second = find.byKey(const ValueKey('Hücre 1'));
    expect(tester.getSize(first), const Size(156, 60));
    expect(
      tester.getTopLeft(second) - tester.getTopLeft(first),
      const Offset(164, 0),
    );
    expect(find.text('Hücre 49'), findsNothing);
    await tester.scrollUntilVisible(find.text('Hücre 49'), 250, maxScrolls: 20);
    expect(find.text('Hücre 49').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sliver bölümleri tek kaydırma alanını paylaşır', (tester) async {
    await tester.pumpWidget(const ScrollApp());
    await tester.tap(find.text('Görünümü değiştir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Görünümü değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Karma'), findsOneWidget);
    expect(find.text('Ortak başlık').hitTestable(), findsOneWidget);
    expect(find.byType(Scrollable), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Karma hücre 7'),
      150,
      maxScrolls: 10,
    );
    expect(find.text('Karma hücre 7').hitTestable(), findsOneWidget);
    expect(find.text('Ortak başlık').hitTestable(), findsNothing);
    await tester.tap(find.text('Görünümü değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Liste'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
