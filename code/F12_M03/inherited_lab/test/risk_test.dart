import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inherited_lab/counter_scope.dart';

class ReferenceScope extends InheritedWidget {
  const ReferenceScope({super.key, required this.source, required super.child});
  final ValueNotifier<int> source;
  static ReferenceScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ReferenceScope>();
    if (scope == null) throw FlutterError('ReferenceScope yok');
    return scope;
  }

  @override
  bool updateShouldNotify(ReferenceScope oldWidget) =>
      source != oldWidget.source;
}

void main() {
  testWidgets('aynı child ile veri eşitliği ve callback değişimi ayrılır', (
    tester,
  ) async {
    var builds = 0;
    var selected = '';
    void first() => selected = 'first';
    void second() => selected = 'second';
    final consumer = Builder(
      builder: (context) {
        builds += 1;
        final scope = CounterScope.of(context);
        return Column(
          children: [
            Text('Test: ${scope.count}'),
            GestureDetector(
              onTap: scope.onIncrement,
              child: const Text('Çağır'),
            ),
          ],
        );
      },
    );
    Widget tree(int count, VoidCallback callback) => Directionality(
      textDirection: TextDirection.ltr,
      child: CounterScope(count: count, onIncrement: callback, child: consumer),
    );
    await tester.pumpWidget(tree(0, first));
    expect(builds, 1);
    await tester.pumpWidget(tree(0, first));
    expect(builds, 1);
    await tester.pumpWidget(tree(1, first));
    expect(builds, 2);
    expect(find.text('Test: 1'), findsOneWidget);
    await tester.pumpWidget(tree(1, second));
    expect(builds, 3);
    await tester.tap(find.text('Çağır'));
    expect(selected, 'second');
  });

  testWidgets('maybeOf null ve of açık hata verir', (tester) async {
    CounterScope? optional;
    Object? failure;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          optional = CounterScope.maybeOf(context);
          try {
            CounterScope.of(context);
          } on FlutterError catch (error) {
            failure = error;
          }
          return const SizedBox.shrink();
        },
      ),
    );
    expect(optional, isNull);
    expect(failure, isA<FlutterError>());
    expect(failure.toString(), contains('CounterScope bulunamadı'));
  });

  testWidgets('yalın inherited scope notifierı otomatik dinlemez', (
    tester,
  ) async {
    final source = ValueNotifier<int>(0);
    var builds = 0;
    final consumer = Builder(
      builder: (context) {
        builds += 1;
        return Text('Referans: ${ReferenceScope.of(context).source.value}');
      },
    );
    Widget tree() => Directionality(
      textDirection: TextDirection.ltr,
      child: ReferenceScope(source: source, child: consumer),
    );
    await tester.pumpWidget(tree());
    source.value = 1;
    await tester.pump();
    expect(find.text('Referans: 0'), findsOneWidget);
    await tester.pumpWidget(tree());
    expect(builds, 1);
    expect(find.text('Referans: 0'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    source.dispose();
  });
}
