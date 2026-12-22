import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feedback_lab/main.dart';

import 'feedback_test.dart' show openLab;

void main() {
  for (final fail in [false, true]) {
    testWidgets('beklerken geri, geç sonuç sessizce bırakılır: $fail', (
      tester,
    ) async {
      await openLab(tester);
      await tester.tap(find.text(fail ? 'Hatalı kayıt dene' : 'Kaydet'));
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(find.text('Laboratuvarı aç'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('dialog açıkken bütün ağaç güvenle kaldırılır', (tester) async {
    await openLab(tester);
    await tester.tap(find.text('Onay sor'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('dar ekran ve büyük metin', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(1.5)),
          child: child!,
        ),
        home: const FeedbackPage(),
      ),
    );
    await tester.tap(find.text('Onay sor'));
    await tester.pumpAndSettle();
    expect(find.text('Kaydı sil?'), findsOneWidget);
    final dialogContext = tester.element(find.byType(AlertDialog));
    expect(MediaQuery.textScalerOf(dialogContext).scale(16), 24);
    expect(MediaQuery.sizeOf(dialogContext), const Size(360, 640));
    expect(tester.takeException(), isNull);
  });
}
