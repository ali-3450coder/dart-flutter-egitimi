import 'package:flutter_test/flutter_test.dart';
import 'package:test_lab/main.dart';

void main() {
  testWidgets('ilk kare ve bir dokunma', (tester) async {
    await tester.pumpWidget(const CounterApp());
    expect(find.text('Sayaç: 0'), findsOneWidget);
    expect(find.text('Sayaç: 1'), findsNothing);
    await tester.tap(find.text('Artır'));
    // tap olay yollar; planlanan build henüz çalıştırılmadı.
    expect(find.text('Sayaç: 0'), findsOneWidget);
    await tester.pump();
    expect(find.text('Sayaç: 1'), findsOneWidget);
    expect(find.text('Sayaç: 0'), findsNothing);
  });
}
