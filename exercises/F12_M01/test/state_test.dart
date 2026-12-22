import 'package:flutter_test/flutter_test.dart';
import 'package:state_lab/main.dart';

void main() {
  testWidgets('iki kontrol tek kaynağı değiştirir', (tester) async {
    await tester.pumpWidget(const StateLab());
    expect(find.text('Favori adedi: 0'), findsOneWidget);
    await tester.tap(find.text('Favoriye ekle'));
    await tester.pump();
    expect(find.text('Favori adedi: 1'), findsOneWidget);
    expect(find.text('Detay: favori'), findsOneWidget);
    await tester.tap(find.text('Detaydan değiştir'));
    await tester.pump();
    expect(find.text('Favori adedi: 0'), findsOneWidget);
    expect(find.text('Detay: normal'), findsOneWidget);
  });
}
