import 'package:flutter_test/flutter_test.dart';
import 'package:inherited_lab/main.dart';

void main() {
  testWidgets('sahip ve sabit child bağımlısı birlikte güncellenir', (
    tester,
  ) async {
    await tester.pumpWidget(const InheritedLab());
    expect(find.text('Üst context: kapsam yok'), findsOneWidget);
    expect(find.text('Tüketici: 0'), findsOneWidget);
    expect(find.text('İç kapsam: 99'), findsOneWidget);
    await tester.tap(find.text('Artır'));
    await tester.pump();
    expect(find.text('Sahip: 1'), findsOneWidget);
    expect(find.text('Tüketici: 1'), findsOneWidget);
    expect(find.text('İç kapsam: 99'), findsOneWidget);
  });
}
