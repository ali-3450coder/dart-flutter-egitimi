import 'package:asset_lab/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('main kök uygulamayı bağlar', (tester) async {
    app.main();
    await tester.pump();
    expect(find.text('Merhaba Öğrenci'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('yeni yapılandırma metni değiştirir, eski nesne sabittir', (
    tester,
  ) async {
    const first = app.GreetingApp(message: 'İlk yapılandırma');
    await tester.pumpWidget(first);
    expect(find.text('İlk yapılandırma'), findsOneWidget);
    await tester.pumpWidget(
      const app.GreetingApp(message: 'Yeni yapılandırma'),
    );
    expect(find.text('Yeni yapılandırma'), findsOneWidget);
    expect(find.text('İlk yapılandırma'), findsNothing);
    expect(first.message, 'İlk yapılandırma');
    expect(tester.takeException(), isNull);
  });
}
