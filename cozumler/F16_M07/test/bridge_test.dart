import 'dart:async';

import 'package:bridge_lab/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class ProbeApi extends BridgeApi {
  const ProbeApi(this.controller);
  final StreamController<int> controller;

  @override
  Stream<int> ticks() => controller.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(BridgeApi.methods, null));

  test('method_channel_sends_typed_map', () async {
    messenger.setMockMethodCallHandler(BridgeApi.methods, (call) async {
      expect(call.method, 'double');
      expect(call.arguments, {'value': 7});
      return 14;
    });
    expect(await const BridgeApi().doubleValue(7), 14);
  });

  test('platform_error_keeps_its_code', () async {
    messenger.setMockMethodCallHandler(BridgeApi.methods, (call) async {
      throw PlatformException(code: 'BAD_VALUE');
    });
    await expectLater(
      const BridgeApi().doubleValue(-1),
      throwsA(
        isA<PlatformException>().having(
          (error) => error.code,
          'code',
          'BAD_VALUE',
        ),
      ),
    );
  });

  testWidgets('stop_cancels_the_native_event_subscription', (tester) async {
    var cancellations = 0;
    final controller = StreamController<int>(
      onCancel: () async {
        cancellations++;
      },
    );
    addTearDown(controller.close);
    await tester.pumpWidget(
      MaterialApp(home: BridgePage(api: ProbeApi(controller))),
    );
    await tester.tap(find.text('Olayları başlat'));
    controller.add(1);
    await tester.pump();
    expect(find.text('Olay: 1'), findsOneWidget);
    await tester.tap(find.text('Olayları durdur'));
    await tester.pumpAndSettle();
    expect(cancellations, 1);
    expect(find.text('Dinleyici kapalı'), findsOneWidget);
  });
}
