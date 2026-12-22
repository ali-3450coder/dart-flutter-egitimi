import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widget_lab/main.dart';

void main() {
  testWidgets('filter: text entry key ve 299/300 ms frame sınırı', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogPage()));
    expect(find.text('Seçilen: 0'), findsOneWidget);
    final input = find.byKey(const ValueKey('query'));
    expect(input, findsOneWidget);
    await tester.enterText(input, 'Çay 12');
    await tester.tap(find.byKey(const ValueKey('apply')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 299));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('products')),
        matching: find.text('Çay 12'),
      ),
      findsOneWidget,
    );
    expect(find.text('Kahve'), findsNothing);
    final row = find.byKey(const ValueKey('row-Çay 12'));
    final checkbox = find.descendant(of: row, matching: find.byType(Checkbox));
    expect(checkbox, findsOneWidget);
    await tester.tap(checkbox);
    // Tap state'i değiştirir; yeni Text frame ile gözlenir.
    await tester.pump();
    expect(find.text('Seçilen: 1'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('gesture: listeyi sürükle ve doğru satırın checkboxına bas', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogPage()));
    final row = find.byKey(const ValueKey('row-Çay 12'));
    expect(row.hitTestable(), findsNothing);
    await tester.drag(
      find.byKey(const ValueKey('products')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(row.hitTestable(), findsOneWidget);
    final checkbox = find.descendant(of: row, matching: find.byType(Checkbox));
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(find.text('Seçilen: 1'), findsOneWidget);
  });

  testWidgets('empty: eşleşmeyen metin açık boş durum verir', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogPage()));
    await tester.enterText(find.byKey(const ValueKey('query')), 'Su');
    await tester.tap(find.byKey(const ValueKey('apply')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Sonuç yok'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });
}
