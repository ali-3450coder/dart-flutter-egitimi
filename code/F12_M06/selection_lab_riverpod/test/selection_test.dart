import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selection_lab_riverpod/main.dart';
import 'package:selection_lab_riverpod/selection_notifier.dart';

void main() {
  testWidgets('ekleme ve sıfırlama aynı kaynaktan çizilir', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SelectionApp()));
    expect(find.text('Seçilen: 0'), findsOneWidget);
    await tester.tap(find.text('Ürün ekle'));
    await tester.pump();
    expect(find.text('Seçilen: 1'), findsOneWidget);
    await tester.tap(find.text('Ürün ekle'));
    await tester.pump();
    expect(find.text('Seçilen: 2'), findsOneWidget);
    await tester.tap(find.text('Sıfırla'));
    await tester.pump();
    expect(find.text('Seçilen: 0'), findsOneWidget);
  });

  test('notifier state değişimi yalnız gerçek değişimde bildirir', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var notices = 0;
    container.listen<int>(selectionProvider, (prev, next) => notices++);
    container.read(selectionProvider.notifier).reset();
    expect(notices, 0);
    container.read(selectionProvider.notifier).add();
    container.read(selectionProvider.notifier).reset();
    expect(container.read(selectionProvider), 0);
    expect(notices, 2);
  });

  testWidgets('scope yeniden kurulunca eski seçim taşınmaz', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SelectionApp()));
    await tester.tap(find.text('Ürün ekle'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const ProviderScope(child: SelectionApp()));
    expect(find.text('Seçilen: 0'), findsOneWidget);
  });
}
