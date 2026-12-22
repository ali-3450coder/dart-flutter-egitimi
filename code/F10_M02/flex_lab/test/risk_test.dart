import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flex_lab/axis_lab.dart';

void main() {
  testWidgets('unbounded Column reddedilir ve sonlu sınırla onarılır', (
    tester,
  ) async {
    final errors = <FlutterErrorDetails>[];
    final previousHandler = FlutterError.onError;
    FlutterError.onError = errors.add;
    try {
      await tester.pumpWidget(
        const MaterialApp(home: NestedColumn(bounded: false)),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      FlutterError.onError = previousHandler;
    }
    final flexError = errors.firstWhere(
      (details) => details.exceptionAsString().contains(
        'RenderFlex children have non-zero flex but incoming height constraints are unbounded',
      ),
    );
    expect(flexError.exception, isFlutterError);
    debugPrint(flexError.exceptionAsString().split('\n').first);
    await tester.pumpWidget(
      const MaterialApp(home: NestedColumn(bounded: true)),
    );
    expect(tester.getSize(find.byKey(const ValueKey('vertical'))).height, 150);
    expect(tester.takeException(), isNull);
  });
}
