import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sıkı sınır altında padding içerikten alan tüketir', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 100,
            height: 60,
            child: Padding(
              padding: EdgeInsets.all(40),
              child: SizedBox(key: ValueKey('content'), width: 80, height: 40),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('content'))),
      const Size(20, 0),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 100,
            height: 60,
            child: Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(key: ValueKey('content'), width: 80, height: 40),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('content'))),
      const Size(80, 40),
    );
    expect(tester.takeException(), isNull);
  });
}
