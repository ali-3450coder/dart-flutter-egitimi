import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel_summary/product_client.dart';
import 'package:sentinel_summary/product_view.dart';

import 'product_support.dart';

void main() {
  testWidgets(
    'Narrow UI clears failed/partial state, retries real HTTP and logs out',
    (tester) async {
      final h = ProductHarness();
      await tester.runAsync(
        () => HttpOverrides.runWithHttpOverrides(
          () => h.open(fault: 'interrupt_once'),
          LocalHttpOverrides(),
        ),
      );
      final actual = await tester.runAsync(
        () => HttpOverrides.runWithHttpOverrides(
          () => ProductClient(h.endpoint, h.analyst).load(),
          LocalHttpOverrides(),
        ),
      );
      if (actual == null) throw StateError('Real HTTP snapshot unavailable');
      var calls = 0;
      final semantics = tester.ensureSemantics();
      try {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        await tester.pumpWidget(
          ProductApp(
            load: (_, _) async {
              calls++;
              if (calls == 1) throw const FormatException('PRIVATE_DIAGNOSTIC');
              return actual;
            },
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        expect(FocusManager.instance.primaryFocus, isNotNull);
        await tester.enterText(
          find.byType(TextField).at(1),
          'synthetic-ui-input',
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(find.text('Olayları incele'));
        await tester.pumpAndSettle();
        expect(
          find.text('Olaylar veya tamamlanmış açıklama alınamadı.'),
          findsOneWidget,
        );
        expect(find.textContaining('PRIVATE_DIAGNOSTIC'), findsNothing);
        expect(find.textContaining('Yerel fake AI:'), findsNothing);
        await tester.tap(find.text('Tekrar dene'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Yerel fake AI:'), findsOneWidget);
        expect(
          find.text('Olaylar veya tamamlanmış açıklama alınamadı.'),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
        await tester.binding.setSurfaceSize(const Size(1024, 768));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Oturumu temizle'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Yerel fake AI:'), findsNothing);
        expect(find.byType(Card), findsNothing);
        expect(
          tester
              .widget<TextField>(find.byType(TextField).at(1))
              .controller!
              .text,
          isEmpty,
        );
        expect(ProductClient.activeClients, 0);
      } finally {
        semantics.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.binding.setSurfaceSize(null);
        await tester.runAsync(h.close);
      }
    },
  );
}
