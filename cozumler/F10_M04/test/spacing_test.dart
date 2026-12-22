import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spacing_lab/main.dart';

void main() {
  testWidgets('iç dış boşluk ve Container eşdeğerliği', (tester) async {
    await tester.pumpWidget(const SpacingApp());
    final outer = find.byKey(const ValueKey('outer'));
    final body = find.byKey(const ValueKey('body'));
    final content = find.byKey(const ValueKey('content'));
    final container = find.byKey(const ValueKey('container'));
    final containerContent = find.byKey(const ValueKey('containerContent'));
    expect(tester.getSize(content), const Size(80, 40));
    expect(tester.getSize(body), const Size(112, 72));
    expect(tester.getSize(outer), const Size(128, 88));
    expect(
      tester.getTopLeft(body) - tester.getTopLeft(outer),
      const Offset(8, 8),
    );
    expect(
      tester.getTopLeft(content) - tester.getTopLeft(body),
      const Offset(16, 16),
    );
    expect(tester.getSize(container), tester.getSize(outer));
    expect(
      tester.getTopLeft(containerContent) - tester.getTopLeft(container),
      const Offset(24, 24),
    );
    await tester.tap(find.text('İç boşluğu değiştir'));
    await tester.pump();
    expect(find.text('İç boşluk 24'), findsOneWidget);
    expect(tester.getSize(content), const Size(80, 40));
    expect(tester.getSize(body), const Size(128, 88));
    expect(tester.getSize(outer), const Size(144, 104));
    expect(tester.getSize(container), tester.getSize(outer));
    expect(
      tester.getTopLeft(content) - tester.getTopLeft(body),
      const Offset(24, 24),
    );
    await tester.tap(find.text('İç boşluğu değiştir'));
    await tester.pump();
    expect(tester.getSize(outer), const Size(128, 88));
    expect(tester.takeException(), isNull);
  });

  testWidgets('simetrik değer her ilgili kenara uygulanır', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: Padding(
            key: ValueKey('padding'),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: SizedBox(key: ValueKey('child'), width: 80, height: 40),
          ),
        ),
      ),
    );
    final padding = find.byKey(const ValueKey('padding'));
    final child = find.byKey(const ValueKey('child'));
    expect(tester.getSize(padding), const Size(104, 52));
    expect(
      tester.getTopLeft(child) - tester.getTopLeft(padding),
      const Offset(12, 6),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('bileşim child girdisiyle farklı içerik kabul eder', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: InsetTile(
            child: SizedBox(key: ValueKey('small'), width: 40, height: 20),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('body'))),
      const Size(72, 52),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('outer'))),
      const Size(88, 68),
    );
    expect(tester.takeException(), isNull);
  });
}
