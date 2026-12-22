import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:release_lab/main.dart';

const _channel = MethodChannel('release_smoke_lab');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  testWidgets('basarili kayit durumu gosterilir', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (call) async => call.method == 'save',
        );
    await tester.pumpWidget(const ReleaseLab());
    await tester.pumpAndSettle();
    expect(find.text('Henüz kayıt yok'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Kontrolü kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Kontrol kaydedildi'), findsOneWidget);
  });

  testWidgets('basarisiz yazma kaydedildi sayilmaz', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (_) async => false);
    await tester.pumpWidget(const ReleaseLab());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Kontrolü kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt yazılamadı'), findsOneWidget);
    expect(find.text('Kontrol kaydedildi'), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('yeniden acilista Android kaydi gosterilir', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (_) async => true);
    await tester.pumpWidget(const ReleaseLab());
    await tester.pumpAndSettle();
    expect(find.text('Kayıt diskte bulundu'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets(
    'bilinen kusur: acilista okuma hatasindan sonra dugme kapali kalir',
    (tester) async {
      // _read PlatformException yakalarsa _saved hiç atanmaz, null kalır.
      // Düğmenin koşulu `_busy || _saved != false`'dur: _saved == null
      // olduğunda `null != false` TRUE'dur, yani düğme devre dışı kalır —
      // tıpkı "kayıt bulundu" durumundaki gibi. Kullanıcı okuma hatasını
      // "zaten kayıtlı" ile ayırt edemez ve tekrar deneyemez.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            throw PlatformException(code: 'io_error');
          });
      await tester.pumpWidget(const ReleaseLab());
      await tester.pumpAndSettle();
      expect(find.text('Kayıt okunamadı'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    },
  );
}
