import 'package:flutter_test/flutter_test.dart';
import 'package:inherited_lab/main.dart';

void main() {
  testWidgets('rozet dış kapsamı okur iç kapsam onu gölgelemez', (
    tester,
  ) async {
    await tester.pumpWidget(const InheritedLab());
    expect(find.text('Rozet: 0'), findsOneWidget);
    await tester.tap(find.text('Artır'));
    await tester.pump();
    expect(find.text('Rozet: 1'), findsOneWidget);
    expect(find.text('Tüketici: 1'), findsOneWidget);
    expect(find.text('İç kapsam: 99'), findsOneWidget);
  });
}
