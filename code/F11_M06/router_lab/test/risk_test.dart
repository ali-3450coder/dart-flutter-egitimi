import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:router_lab/main.dart';
import 'package:router_lab/routing.dart';

void main() {
  test(
    'bozuk yol, yinelenen/ek parametre, encoded ve sınır kimlikleri reddedilir',
    () {
      for (final text in [
        '/missing',
        '/lessons/0',
        '/lessons/4',
        '/lessons/01',
        '/lessons/a',
        '/lessons/1/extra',
        '/lessons/1?mode=',
        '/lessons/1?mode=full&mode=short',
        '/lessons/1?token=x',
        '/?mode=short',
        '/lessons/%2F',
        '/lessons/1/',
        '/lessons/1?mode=%GG',
        '/lessons/1?mode=%C3',
        '/lessons/%',
        '/lessons/1#part',
        'https://example.com/lessons/1',
      ]) {
        final uri = Uri.parse(text);
        expect(LessonPath.fromUri(uri).errorUri, uri, reason: text);
      }
      expect(LessonPath.fromUri(Uri.parse('/lessons/%31')).lessonId, 1);
      for (int id = 1; id <= 3; id++) {
        final path = LessonPath.fromUri(Uri.parse('/lessons/$id'));
        expect(path.lessonId, id);
        expect(path.mode, 'short');
        expect(LessonPath.fromUri(path.uri).uri, path.uri);
      }
    },
  );

  testWidgets(
    'hata route URI korunur, düzeltme gelir, eski page removal yeniyi silmez',
    (tester) async {
      final provider = PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(
          uri: Uri.parse('/lessons/2?mode=other'),
        ),
      );
      addTearDown(provider.dispose);
      await tester.pumpWidget(RoutingApp(provider: provider));
      await tester.pumpAndSettle();
      expect(find.text('Geçersiz bağlantı'), findsOneWidget);
      expect(provider.value.uri.query, 'mode=other');
      provider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('/lessons/3?mode=full')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ders 3'), findsOneWidget);
      expect(find.text('Geçersiz bağlantı'), findsNothing);
      final delegate =
          Router.of<Object>(tester.element(find.text('Ders 3'))).routerDelegate
              as LessonDelegate;
      int notifications = 0;
      void countNotification() => notifications++;
      delegate.addListener(countNotification);
      delegate.showPath(
        tester.element(find.text('Ders 3')),
        delegate.currentConfiguration,
      );
      expect(notifications, 0);
      delegate.removeListener(countNotification);
      final oldPath = delegate.currentConfiguration;
      await tester.tap(find.byKey(const ValueKey('mode')));
      await tester.pumpAndSettle();
      final navigator = tester.widget<Navigator>(find.byType(Navigator));
      navigator.onDidRemovePage!(
        MaterialPage<void>(key: oldPath.pageKey, child: const SizedBox()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ders 3'), findsOneWidget);
      expect(find.text('Görünüm: Kısa'), findsOneWidget);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final width in [400.0, 1000.0]) {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpAndSettle();
        expect(find.text('Görünüm: Kısa'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
      debugPrint(
        'ROUTER RISK: invalid URI; duplicate query; round trip; error recovery; stale removal; widths',
      );
    },
  );
}
