import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state_lab/main.dart';

void main() {
  testWidgets('child kaldırılırken ortak veri korunur local veri sıfırlanır', (
    tester,
  ) async {
    await tester.pumpWidget(const StateLab());
    await tester.tap(find.text('Favoriye ekle'));
    await tester.tap(find.text('Açıklamayı aç/kapat'));
    await tester.pump();
    expect(find.text('Bu açıklama yalnız detaya aittir.'), findsOneWidget);
    await tester.tap(find.text('Detayı kaldır'));
    await tester.pump();
    expect(find.byType(DetailPanel), findsNothing);
    expect(find.text('Favori adedi: 1'), findsOneWidget);
    await tester.tap(find.text('Detayı kur'));
    await tester.pump();
    expect(find.text('Detay: favori'), findsOneWidget);
    expect(find.text('Bu açıklama yalnız detaya aittir.'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const StateLab());
    expect(find.text('Favori adedi: 0'), findsOneWidget);
  });
}
