import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navigation_lab/main.dart';

void main() {
  testWidgets(
    'push bekler, sonuç parent üzerinde gösterilir; geri null döner',
    (tester) async {
      await tester.pumpWidget(const NavigationApp());
      expect(find.byType(BackButton), findsNothing);
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      expect(find.text('Renk seçimi'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('open'), skipOffstage: false),
            )
            .onPressed,
        isNull,
      );
      expect(find.text('Henüz seçim yok'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('choose')));
      await tester.pumpAndSettle();
      expect(find.text('Seçilen: Mavi'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Seçim iptal edildi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
