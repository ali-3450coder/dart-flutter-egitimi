import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_lab/main.dart';

void main() {
  testWidgets('bozuk byte hata görünümü verir; sınır200x160 kalır', (
    tester,
  ) async {
    await tester.pumpWidget(const MediaApp());
    await tester.tap(find.text('Bozuk görseli dene'));
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/broken.png'),
        tester.element(find.byType(Image)),
        onError: (error, stackTrace) {},
      );
    });
    await tester.pumpAndSettle();
    expect(find.text('Görsel açılamadı'), findsOneWidget);
    final box = find
        .ancestor(of: find.byType(Image), matching: find.byType(SizedBox))
        .first;
    expect(tester.getSize(box), const Size(200, 160));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ilk kare callback sözleşmesi kontrollü girdilerle sınanır', (
    tester,
  ) async {
    Widget fixture(int? frame, bool sync) => MaterialApp(
      home: Builder(
        builder: (context) =>
            firstFrame(context, const Text('Hazır'), frame, sync),
      ),
    );
    await tester.pumpWidget(fixture(null, false));
    expect(find.text('Görsel hazırlanıyor'), findsOneWidget);
    await tester.pumpWidget(fixture(0, false));
    expect(find.text('Hazır'), findsOneWidget);
    await tester.pumpWidget(fixture(null, true));
    expect(find.text('Hazır'), findsOneWidget);
    debugPrint(
      'IMAGE RISK: corrupt bytes handled; frame callback contract checked',
    );
  });
}
