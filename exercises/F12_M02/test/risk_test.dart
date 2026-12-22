import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenable_lab/counter_model.dart';
import 'package:listenable_lab/main.dart';

class ProbeCounter extends CounterModel {
  bool get listening => hasListeners;
}

void main() {
  test('add remove ve değişiklik başına tek bildirim', () {
    final model = CounterModel();
    var calls = 0;
    void listener() => calls += 1;
    model.addListener(listener);
    model.clear();
    expect(calls, 0);
    for (var i = 0; i < 5; i += 1) {
      model.increment();
    }
    expect(model.count, 3);
    expect(calls, 3);
    model.removeListener(listener);
    model.clear();
    expect(calls, 3);
    model.dispose();
  });

  test('ValueNotifier eşitlik ve mutable liste sınırı', () {
    final flag = ValueNotifier<bool>(false);
    var flags = 0;
    void flagListener() => flags += 1;
    flag.addListener(flagListener);
    flag.value = false;
    flag.value = true;
    flag.value = true;
    expect(flags, 1);
    flag.removeListener(flagListener);
    flag.dispose();

    final items = ValueNotifier<List<int>>(<int>[]);
    var lists = 0;
    void listListener() => lists += 1;
    items.addListener(listListener);
    items.value.add(1);
    expect(items.value, <int>[1]);
    expect(lists, 0);
    items.value = items.value;
    expect(lists, 0);
    items.value = List<int>.unmodifiable(<int>[1, 2]);
    expect(lists, 1);
    expect(() => items.value.add(3), throwsUnsupportedError);
    items.removeListener(listListener);
    items.dispose();
  });

  testWidgets('builder scope child ve otomatik abonelik temizliği', (
    tester,
  ) async {
    final model = ProbeCounter();
    var outerBuilds = 0;
    var dynamicBuilds = 0;
    var childBuilds = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) {
            outerBuilds += 1;
            return ListenableBuilder(
              listenable: model,
              child: Builder(
                builder: (context) {
                  childBuilds += 1;
                  return const Text('Sabit');
                },
              ),
              builder: (context, child) {
                dynamicBuilds += 1;
                return Column(children: [child!, Text('${model.count}')]);
              },
            );
          },
        ),
      ),
    );
    expect(model.listening, isTrue);
    model.increment();
    await tester.pump();
    expect(outerBuilds, 1);
    expect(dynamicBuilds, 2);
    expect(childBuilds, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(model.listening, isFalse);
    model.dispose();
  });

  testWidgets('sahip widget kaldırılınca hata üretmez', (tester) async {
    await tester.pumpWidget(const ListenableLab());
    await tester.tap(find.text('Artır'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}
