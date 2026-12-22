import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:device_lab/main.dart' as app;

// Gerçek saat/ağ yerine testin serbest bıraktığı tek işlem.
class ControlledSave {
  Completer<void> pending = Completer<void>();
  int calls = 0;

  Future<void> call() {
    calls++;
    return pending.future;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('çift dokunuş tek kayıt üretir', (tester) async {
    final service = ControlledSave();
    app.startApp(service.call);
    await tester.pumpAndSettle();
    expect(find.text('Kayıt: 0'), findsOneWidget);
    final save = find.byKey(const ValueKey('save'));
    await tester.tap(save);
    // Frame çizilmeden düğme eski callback'i taşıyabilir.
    await tester.tap(save);
    await tester.pump();
    expect(find.text('Kaydediliyor'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    service.pending.complete();
    await tester.pumpAndSettle();
    expect(service.calls, 1, reason: 'duplicate_request');
    expect(find.text('Kayıt: 1'), findsOneWidget);
    expect(find.text('Kayıt alındı'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
  });

  testWidgets('hata sayacı artırmaz; tekrar deneme iyileşir', (tester) async {
    final service = ControlledSave();
    app.startApp(service.call);
    await tester.pumpAndSettle();
    final save = find.byKey(const ValueKey('save'));
    await tester.tap(save);
    await tester.pump();
    service.pending.completeError(StateError('fixture_unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt: 0'), findsOneWidget);
    expect(find.text('Kayıt başarısız; tekrar dene'), findsOneWidget);
    service.pending = Completer<void>();
    await tester.tap(save);
    await tester.pump();
    service.pending.complete();
    await tester.pumpAndSettle();
    expect(service.calls, 2);
    expect(find.text('Kayıt: 1'), findsOneWidget);
    expect(find.text('Kayıt alındı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
