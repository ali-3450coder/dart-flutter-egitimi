import 'package:asset_lab/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class WrongContextPage extends StatelessWidget {
  const WrongContextPage({super.key});

  @override
  Widget build(BuildContext context) {
    Scaffold.of(context);
    return const Scaffold();
  }
}

void main() {
  testWidgets('main alt context ile Scaffold bulur', (tester) async {
    app.main();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Başlık yok'), findsOneWidget);
  });

  testWidgets('en yakın iç Scaffold dış kapsamdan ayrılır', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Dış başlık')),
          body: const app.ScopePage(),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Başlık yok'), findsOneWidget);
    expect(find.text('Başlık var'), findsNothing);
  });

  testWidgets('üst context yeni alt Scaffold bulamaz', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WrongContextPage()));
    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    expect(
      error.toString(),
      contains(
        'Scaffold.of() called with a context that does not contain a Scaffold.',
      ),
    );
    await tester.pumpWidget(const app.ContextApp());
    expect(tester.takeException(), isNull);
    expect(find.text('Başlık yok'), findsOneWidget);
  });
}
