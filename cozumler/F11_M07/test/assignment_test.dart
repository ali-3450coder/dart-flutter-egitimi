import 'package:flutter_test/flutter_test.dart';

import 'feedback_test.dart' show openLab;

void main() {
  testWidgets('bağımsız görev: Liste seçimi', (tester) async {
    await openLab(tester);
    await tester.tap(find.text('Görünüm seç'));
    await tester.pumpAndSettle();
    expect(find.text('Liste'), findsOneWidget);
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    expect(find.text('Liste'), findsOneWidget);
  });
}
