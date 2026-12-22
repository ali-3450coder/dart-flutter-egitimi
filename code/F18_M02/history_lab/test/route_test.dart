import 'package:flutter_test/flutter_test.dart';
import 'package:history_lab/main.dart';

void main() {
  test('rota URI yolu ekrani secer', () {
    expect(screenTitle(Uri.parse('/')), 'Ders listesi');
    expect(screenTitle(Uri.parse('/ders/42?sekme=notlar')), 'Ders 42');
    expect(screenTitle(Uri.parse('/ders/99')), 'Sayfa bulunamadi');
  });

  testWidgets('ekrandaki dugme ders rotasini acar', (tester) async {
    await tester.pumpWidget(const HistoryLab());
    await tester.pumpAndSettle();
    expect(find.text('Ders listesi'), findsOneWidget);
    await tester.tap(find.text('Ders 42 ac'));
    await tester.pumpAndSettle();
    expect(find.text('Ders 42'), findsOneWidget);
  });
}
