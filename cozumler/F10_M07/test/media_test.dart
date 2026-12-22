import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_lab/main.dart';

void main() {
  testWidgets('başlık tek satır ellipsis ve tam semantics taşır', (
    tester,
  ) async {
    await tester.pumpWidget(const MediaApp());
    final text = tester.widget<Text>(find.byKey(const ValueKey('headline')));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.semanticsLabel, headline);
    expect(text.style!.fontFamily, 'LessonRoboto');
    final richText = find.descendant(
      of: find.byKey(const ValueKey('headline')),
      matching: find.byType(RichText),
    );
    expect(richText, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(richText);
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(tester.getSize(find.byKey(const ValueKey('headline'))).width, 240);
    final data = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
    expect(data.lengthInBytes, greaterThan(1000));
  });

  testWidgets('yerel görsel çözülür ve contain cover değişir', (tester) async {
    await tester.pumpWidget(const MediaApp());
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/banner.png'),
        tester.element(find.byType(Image)),
      );
    });
    await tester.pumpAndSettle();
    expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
    expect(find.text('Görsel hazırlanıyor'), findsNothing);
    expect(find.text('Görsel açılamadı'), findsNothing);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    await tester.tap(find.text('Sığdırmayı değiştir'));
    await tester.pumpAndSettle();
    expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.cover);
  });
}
