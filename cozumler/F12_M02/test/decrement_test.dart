import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenable_lab/main.dart';
import 'package:listenable_lab/counter_model.dart';

void main() {
  test('azalt alt sınırda bildirmez gerçek değişiklikte bildirir', () {
    final model = CounterModel();
    var calls = 0;
    void listener() => calls += 1;
    model.addListener(listener);
    model.decrement();
    expect(calls, 0);
    model.increment();
    model.decrement();
    model.decrement();
    expect(model.count, 0);
    expect(calls, 2);
    model.removeListener(listener);
    model.dispose();
  });
  testWidgets('Azalt düğmesi sıfırda disabled ve ipucunu korur', (
    tester,
  ) async {
    await tester.pumpWidget(const ListenableLab());
    TextButton button() =>
        tester.widget<TextButton>(find.widgetWithText(TextButton, 'Azalt'));
    expect(button().onPressed, isNull);
    await tester.tap(find.text('Artır'));
    await tester.tap(find.text('İpucunu aç/kapat'));
    await tester.pump();
    expect(button().onPressed, isNotNull);
    await tester.tap(find.text('Azalt'));
    await tester.pump();
    expect(find.text('Adet: 0'), findsOneWidget);
    expect(button().onPressed, isNull);
    expect(find.text('Sayaç 0 ile 3 arasındadır.'), findsOneWidget);
  });
}
