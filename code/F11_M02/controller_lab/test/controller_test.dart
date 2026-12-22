import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controller_lab/main.dart';

void main() {
  testWidgets('kullanıcı girdisi ve programatik yükleme farklı bildirilir', (
    tester,
  ) async {
    await tester.pumpWidget(const ControllerApp());
    expect(find.text('Dinlenen metin: Ankara'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'İstanbul');
    await tester.pump();
    expect(find.text('Dinlenen metin: İstanbul'), findsOneWidget);
    expect(find.text('Kullanıcı değişimi: 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('load')));
    await tester.pumpAndSettle();
    expect(find.text('Dinlenen metin: Yeni taslak'), findsOneWidget);
    expect(find.text('İmleç UTF-16 konumu: 11'), findsOneWidget);
    expect(find.text('Kullanıcı değişimi: 1'), findsOneWidget);
  });

  testWidgets(
    'kaynak değişimi eski aboneliği bırakır; kaldır getir metni korur',
    (tester) async {
      await tester.pumpWidget(const ControllerApp());
      await tester.enterText(find.byType(TextField), 'Bursa');
      await tester.tap(find.byKey(const ValueKey('switch')));
      await tester.pumpAndSettle();
      expect(find.text('Etkin kaynak: B'), findsOneWidget);
      expect(find.text('Dinlenen metin: İzmir'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Edirne');
      await tester.pump();
      expect(find.text('Dinlenen metin: Edirne'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('switch')));
      await tester.pumpAndSettle();
      expect(find.text('Dinlenen metin: Bursa'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('toggle')));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byKey(const ValueKey('toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Dinlenen metin: Bursa'), findsOneWidget);
      expect(find.text('Kullanıcı değişimi: 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
