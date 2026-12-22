import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_storage_lab/main.dart';

const _channel = MethodChannel('network_storage_lab');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  testWidgets('yerel işlem ve boş özel kayıt ayrı gösterilir', (tester) async {
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call.method);
          return call.method == 'fetchAndSave' ? 'yerel-not-17' : null;
        });
    await tester.pumpWidget(const NetworkStorageLab());

    await tester.tap(find.widgetWithText(OutlinedButton, 'Özel kaydı oku'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt yok'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, 'Yerel HTTP kaynağını al'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Ağdan alındı ve kaydedildi: yerel-not-17'),
      findsOneWidget,
    );
    expect(calls, ['read', 'fetchAndSave']);
  });

  testWidgets('Android ilkesi reddi ayri bildirilir', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          throw PlatformException(code: 'cleartext_blocked');
        });
    await tester.pumpWidget(const NetworkStorageLab());

    await tester.tap(
      find.widgetWithText(FilledButton, 'Yerel HTTP kaynağını al'),
    );
    await tester.pumpAndSettle();
    expect(find.text('HTTP Android ilkesiyle engellendi'), findsOneWidget);
  });
}
