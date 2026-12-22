import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feedback_lab/main.dart';

Future<void> openLab(WidgetTester tester) async {
  await tester.pumpWidget(const FeedbackApp());
  await tester.tap(find.text('Laboratuvarı aç'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dialog true false ve barrier null sonucunu ayırır', (
    tester,
  ) async {
    await openLab(tester);
    await tester.tap(find.text('Onay sor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Silme onaylandı'), findsOneWidget);
    await tester.tap(find.text('Onay sor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('İptal'), findsOneWidget);
    await tester.tap(find.text('Onay sor'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 100));
    await tester.pumpAndSettle();
    expect(find.text('İptal'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
  testWidgets('sheet seçim ve geri ile null dönüş', (tester) async {
    await openLab(tester);
    await tester.tap(find.text('Görünüm seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayrıntı'));
    await tester.pumpAndSettle();
    expect(find.text('Ayrıntı'), findsOneWidget);
    await tester.tap(find.text('Görünüm seç'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Seçim iptal'), findsOneWidget);
  });
  testWidgets('başarı hata ve çift kayıt engeli', (tester) async {
    await openLab(tester);
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Kaydet'))
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Kaydedildi'), findsOneWidget);
    expect(find.text('Kayıt tamamlandı'), findsOneWidget);
    await tester.tap(find.text('Hatalı kayıt dene'));
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt başarısız'), findsOneWidget);
    expect(find.text('Tekrar deneyin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
