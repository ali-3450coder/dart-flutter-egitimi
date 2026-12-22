import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restoration_lab/main.dart';

Future<void> pushUrl(WidgetTester tester, String url) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(
      MethodCall('pushRouteInformation', <String, Object?>{
        'location': url,
        'state': null,
      }),
    ),
    (_) {},
  );
}

void main() {
  test('yalnız göreli ve tam tanımlı URL kabul edilir', () {
    for (final raw in [
      'https://example.com/lesson/1',
      '//example.com/lesson/1',
      '/lesson/1?x=1',
      '/lesson/1#x',
      '/lesson/01',
      '/lesson/1?',
      '/lesson/1#',
      '/?',
      '/#',
    ]) {
      expect(parseLesson(Uri.parse(raw)), -1);
    }
  });
  testWidgets('platform URL kanalı, geçersiz girdi ve dar ekran', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/lesson/2';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const RestorationApp());
    await tester.pumpAndSettle();
    expect(find.text('Ders 2'), findsOneWidget);
    await pushUrl(tester, '/lesson/1');
    await tester.pumpAndSettle();
    expect(find.text('Ders 1'), findsOneWidget);
    await pushUrl(tester, '/lesson/99?token=secret');
    await tester.pumpAndSettle();
    expect(find.text('Geçersiz bağlantı'), findsOneWidget);
    expect(find.byType(LessonCounter), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pushUrl(tester, '/lesson/2');
    expect(tester.takeException(), isNull);
    debugPrint(
      'RESTORATION RISK: platform channel; invalid URL; narrow viewport; owner disposal',
    );
  });

  testWidgets('geçersiz platform URL eski seçimi canlandırmaz', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const RestorationApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-1')));
    await tester.pumpAndSettle();
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/lesson/99';
    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.text('Geçersiz bağlantı'), findsOneWidget);
    expect(find.byType(LessonCounter), findsNothing);
  });
  for (final raw in ['/?', '/#']) {
    testWidgets('boş bileşenli platform URL restore seçimini ezer: $raw', (
      tester,
    ) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue = '/';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      await tester.pumpWidget(const RestorationApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-1')));
      await tester.pumpAndSettle();
      expect(find.text('Ders 1'), findsOneWidget);
      tester.binding.platformDispatcher.defaultRouteNameTestValue = raw;
      await tester.restartAndRestore();
      await tester.pumpAndSettle();
      expect(find.text('Geçersiz bağlantı'), findsOneWidget);
      expect(find.byType(LessonCounter), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
