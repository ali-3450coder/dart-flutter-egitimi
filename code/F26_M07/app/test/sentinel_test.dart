import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel_desk_demo/main.dart';
import 'package:sentinel_desk_demo/policy.dart';

void main() {
  test('Birim: yinelenen ve görünmez kaynak reddi', () {
    expect(visibleSources(['a'], {'a'}), ['a']);
    expect(visibleSources(['a', 'a'], {'a'}), isNull);
    expect(visibleSources(['z'], {'a'}), isNull);
  });

  testWidgets('Widget: kaynakları ve hata durumunu gösterir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SentinelView(load: () async => (title: 'Bakım', sources: ['a'])),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bakım'), findsOneWidget);
    expect(find.text('Kaynaklar: a'), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(
        home: SentinelView(key: const Key('failure'), load: () async => null),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Erişilemiyor'), findsOneWidget);
  });
}
