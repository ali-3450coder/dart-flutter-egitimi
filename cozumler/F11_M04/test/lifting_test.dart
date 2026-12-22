import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifting_lab/main.dart';

void main() {
  testWidgets(
    'ortak adet iki kardeşte güncel; parent reset local ayrıntıyı korur',
    (tester) async {
      await tester.pumpWidget(const LiftingApp());
      expect(find.text('Editör adedi: 0'), findsOneWidget);
      expect(find.text('Özet: 0 bilet / 0 TL'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('increase')));
      await tester.pump();
      expect(find.text('Editör adedi: 1'), findsOneWidget);
      expect(find.text('Özet: 1 bilet / 20 TL'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('details')));
      await tester.pump();
      expect(find.text('Bilet 20 TL; adet aralığı 0–5.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('increase')));
      await tester.pump();
      expect(find.text('Editör adedi: 2'), findsOneWidget);
      expect(find.text('Özet: 2 bilet / 40 TL'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('reset')));
      await tester.pump();
      expect(find.text('Editör adedi: 0'), findsOneWidget);
      expect(find.text('Özet: 0 bilet / 0 TL'), findsOneWidget);
      expect(find.text('Bilet 20 TL; adet aralığı 0–5.'), findsOneWidget);
    },
  );
}
