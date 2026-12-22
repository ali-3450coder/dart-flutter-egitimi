import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_lab/main.dart';

void main() {
  testWidgets(
    'boş gönderim hataları gösterir; düzeltilen form yerel kabul alır',
    (tester) async {
      await tester.pumpWidget(const FormApp());
      final name = find.byKey(const ValueKey('name'));
      final code = find.byKey(const ValueKey('code'));
      final submit = find.byKey(const ValueKey('submit'));
      expect(find.text('Adınızı yazın.'), findsNothing);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Adınızı yazın.'), findsOneWidget);
      expect(find.text('Kayıt kodunu yazın.'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(
              find.descendant(of: name, matching: find.byType(TextField)),
            )
            .focusNode!
            .hasFocus,
        isTrue,
      );
      await tester.enterText(name, 'Deniz');
      await tester.enterText(code, 'abc');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('LAB- ve üç rakam kullanın: LAB-204.'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(
              find.descendant(of: code, matching: find.byType(TextField)),
            )
            .focusNode!
            .hasFocus,
        isTrue,
      );
      expect(find.textContaining('Yerel kabul:'), findsNothing);
      await tester.enterText(code, 'LAB-204');
      await tester.pumpAndSettle();
      expect(find.text('LAB- ve üç rakam kullanın: LAB-204.'), findsNothing);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Yerel kabul: Deniz / LAB-204'), findsOneWidget);
      await tester.enterText(code, 'LAB-X');
      await tester.pumpAndSettle();
      expect(find.textContaining('Yerel kabul:'), findsNothing);
      expect(find.text('LAB- ve üç rakam kullanın: LAB-204.'), findsOneWidget);
    },
  );
}
