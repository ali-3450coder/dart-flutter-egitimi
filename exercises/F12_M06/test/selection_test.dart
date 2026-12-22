import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selection_lab/main.dart';
import 'package:selection_lab/selection_model.dart';

void main() {
  testWidgets('ekleme ve sıfırlama aynı kaynaktan çizilir', (tester) async {
    await tester.pumpWidget(const SelectionApp());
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

  test('model bildirimi yalnız değişimde üretir', () {
    final model = SelectionModel();
    var notices = 0;
    model.addListener(() => notices++);
    model.reset();
    expect(notices, 0);
    model.add();
    model.reset();
    expect(model.count, 0);
    expect(notices, 2);
    model.dispose();
  });

  testWidgets('scope yeniden kurulunca eski seçim taşınmaz', (tester) async {
    await tester.pumpWidget(const SelectionApp());
    await tester.tap(find.text('Ürün ekle'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const SelectionApp());
    expect(find.text('Seçilen: 0'), findsOneWidget);
  });
}
