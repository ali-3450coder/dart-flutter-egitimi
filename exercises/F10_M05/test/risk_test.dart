import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scroll_lab/main.dart';

void main() {
  testWidgets('sınırsız viewport reddedilir ve sonlu kutuyla onarılır', (
    tester,
  ) async {
    final errors = <FlutterErrorDetails>[];
    final previousHandler = FlutterError.onError;
    FlutterError.onError = errors.add;
    try {
      await tester.pumpWidget(
        const MaterialApp(home: Column(children: [ListPanel()])),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      FlutterError.onError = previousHandler;
    }
    final viewportError = errors.firstWhere(
      (details) => details.exceptionAsString().contains(
        'Vertical viewport was given unbounded height',
      ),
    );
    expect(viewportError.exception, isFlutterError);
    debugPrint(viewportError.exceptionAsString().split('\n').first);
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(children: [SizedBox(height: 300, child: ListPanel())]),
      ),
    );
    expect(tester.getSize(find.byKey(const ValueKey('list'))).height, 300);
    expect(tester.takeException(), isNull);
  });
}
