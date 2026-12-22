import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:router_lab/main.dart';
import 'package:router_lab/routing.dart';

void main() {
  test('URI doğrulanır; geçersiz mode başarı rotasına dönüşmez', () {
    const parser = LessonParser();
    final bad = LessonPath.fromUri(Uri.parse('/lessons/2?mode=other'));
    expect(bad.errorUri, isNotNull);
    final detail = LessonPath.fromUri(Uri.parse('/lessons/2?mode=full'));
    expect(detail.lessonId, 2);
    expect(detail.mode, 'full');
    expect(
      parser.restoreRouteInformation(detail).uri.toString(),
      '/lessons/2?mode=full',
    );
  });

  testWidgets(
    'doğrudan URI, UI→provider, platform geri/ileri bilgisi ve AppBar',
    (tester) async {
      final provider = PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(
          uri: Uri.parse('/lessons/2?mode=full'),
        ),
      );
      addTearDown(provider.dispose);
      await tester.pumpWidget(RoutingApp(provider: provider));
      await tester.pumpAndSettle();
      expect(find.text('Ders 2'), findsOneWidget);
      expect(find.text('Görünüm: Tam'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mode')));
      await tester.pumpAndSettle();
      expect(provider.value.uri.toString(), '/lessons/2?mode=short');
      expect(find.text('Görünüm: Kısa'), findsOneWidget);
      provider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('/lessons/2?mode=full')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Görünüm: Tam'), findsOneWidget);
      provider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('/lessons/2?mode=short')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Görünüm: Kısa'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Ders kataloğu'), findsOneWidget);
      expect(provider.value.uri.path, '/');
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );
}
