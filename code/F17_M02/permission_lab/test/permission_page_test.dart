import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_lab/main.dart';

void main() {
  testWidgets('Ret, gerekçe, ayar ve dönüşte güncel durum', (tester) async {
    final calls = <String>[];
    var status = 'ask';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(permissionChannel, (call) async {
      calls.add(call.method);
      if (call.method == 'request') {
        status = status == 'ask' ? 'rationale' : 'settings';
      }
      if (call.method == 'settings') return null;
      return status;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(permissionChannel, null),
    );

    await tester.pumpWidget(const MaterialApp(home: PermissionPage()));
    await tester.pumpAndSettle();
    expect(calls, ['status']);
    await tester.tap(find.text('Bildirim izni iste'));
    await tester.pumpAndSettle();
    expect(find.text('Yeniden iste'), findsOneWidget);
    await tester.tap(find.text('Hatırlatmaları aç'));
    await tester.pumpAndSettle();
    expect(
      find.text('Yerel hatırlatmalar izin olmadan da açık.'),
      findsOneWidget,
    );
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeniden iste'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bildirim ayarlarını aç'));
    await tester.pumpAndSettle();

    status = 'allowed';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Bildirim izni açık.'), findsOneWidget);
    expect(calls, ['status', 'request', 'request', 'settings', 'status']);
  });

  testWidgets('kanal kayıtlı değilse hata metni gösterilir', (tester) async {
    // Hiçbir setMockMethodCallHandler kurulmaz. Kayıtlı işleyici olmayan
    // kanal MissingPluginException ile tamamlanır; ancak bu yanıt testWidgets'ın
    // sahte zamanında değil gerçek olay döngüsünde gelir. runAsync gerçek
    // async'in ilerlemesine izin verir; pumpAndSettle tek başına yetmez.
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: PermissionPage()));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.text('Android izin durumu alınamadı.'), findsOneWidget);
    expect(find.text('Durumu yenile'), findsOneWidget);
    // Hatırlatma listesi izin hatasından bağımsız erişilebilir kalmalı.
    await tester.tap(find.text('Hatırlatmaları aç'));
    await tester.pumpAndSettle();
    expect(
      find.text('Yerel hatırlatmalar izin olmadan da açık.'),
      findsOneWidget,
    );
  });
}
