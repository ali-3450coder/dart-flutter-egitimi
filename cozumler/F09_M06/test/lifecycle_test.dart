import 'dart:async';

import 'package:asset_lab/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('kurulum config dependency ve sonuç farklı tetiklerdir', (
    tester,
  ) async {
    final events = <String>[];
    final completion = Completer<void>();
    await tester.pumpWidget(
      LifecycleApp(initialOperation: completion.future, onEvent: events.add),
    );
    final finder = find.byType(LifecyclePanel);
    final firstWidget = tester.widget<LifecyclePanel>(finder);
    final state = tester.state(finder);
    expect(events, ['initState', 'didChangeDependencies:light']);
    expect(find.text('A/light/bekliyor'), findsOneWidget);

    await tester.pumpWidget(
      LifecycleApp(
        initialOperation: completion.future,
        onEvent: events.add,
        label: 'B',
      ),
    );
    expect(identical(state, tester.state(finder)), isTrue);
    expect(identical(firstWidget, tester.widget(finder)), isFalse);
    expect(firstWidget.label, 'A');
    expect(events.where((event) => event == 'initState').length, 1);
    expect(events, contains('didUpdateWidget:A->B'));
    expect(find.text('B/light/bekliyor'), findsOneWidget);

    await tester.pumpWidget(
      LifecycleApp(
        initialOperation: completion.future,
        onEvent: events.add,
        label: 'B',
        brightness: Brightness.dark,
      ),
    );
    expect(identical(state, tester.state(finder)), isTrue);
    expect(events, contains('didChangeDependencies:dark'));
    expect(find.text('B/dark/bekliyor'), findsOneWidget);
    completion.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('B/dark/tamam'), findsOneWidget);
    expect(events, contains('result:tamam'));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(state.mounted, isFalse);
    expect(events, containsAllInOrder(['deactivate', 'dispose']));
    expect(tester.takeException(), isNull);
    debugPrint('TRACE ${events.join(' > ')}');
  });

  testWidgets('kaldırma sonrası Future tamamlanması güvenle yok sayılır', (
    tester,
  ) async {
    final events = <String>[];
    final completion = Completer<void>();
    await tester.pumpWidget(
      LifecycleApp(initialOperation: completion.future, onEvent: events.add),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    expect(events, contains('dispose'));
    completion.complete();
    await tester.pump();
    await tester.pump();
    expect(events, contains('ignored'));
    expect(events, isNot(contains('result:tamam')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Future hatası bağlı State içinde hata durumuna dönüşür', (
    tester,
  ) async {
    final events = <String>[];
    final completion = Completer<void>();
    await tester.pumpWidget(
      LifecycleApp(initialOperation: completion.future, onEvent: events.add),
    );
    completion.completeError(StateError('sentetik işlem hatası'));
    await tester.pump();
    await tester.pump();
    expect(find.text('A/light/hata'), findsOneWidget);
    expect(events, contains('result:hata'));
    expect(tester.takeException(), isNull);
  });
}
