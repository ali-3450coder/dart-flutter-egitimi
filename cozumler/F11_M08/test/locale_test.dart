import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:locale_lab/main.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    await initializeDateFormatting('en');
  });
  testWidgets('Dil değişimi sayacı korur ve tüm mesajları yeniler', (
    tester,
  ) async {
    await tester.pumpWidget(const LocaleApp());
    await tester.pumpAndSettle();
    expect(find.text('Randevu kartı'), findsOneWidget);
    expect(find.text('Hoş geldin İpek'), findsOneWidget);
    expect(find.text('Randevu yok'), findsOneWidget);
    expect(find.text('4 Kasım 2026'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add')));
    await tester.pump();
    expect(find.text('1 randevu'), findsOneWidget);
    await tester.tap(find.byKey(const Key('en')));
    await tester.pumpAndSettle();
    expect(find.text('Appointment card'), findsOneWidget);
    expect(find.text('Welcome İpek'), findsOneWidget);
    expect(find.text('1 appointment'), findsOneWidget);
    expect(find.text('November 4, 2026'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add')));
    await tester.pump();
    expect(find.text('2 appointments'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tr')));
    await tester.pumpAndSettle();
    expect(find.text('2 randevu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
