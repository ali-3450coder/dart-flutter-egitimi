import 'package:flutter_test/flutter_test.dart';
import 'package:measure_lab/counter_model.dart';

void main() {
  test('eski snapshot korunur model yeni snapshot yayımlar', () {
    final model = CounterModel();
    final old = model.state;
    model.incrementPrimary();
    expect(old.primary, 0);
    expect(old.secondary, 0);
    expect(model.state.primary, 1);
    expect(identical(old, model.state), isFalse);
    model.dispose();
  });

  test('aynı değerli yeni aday bildirim üretmez ve referans korunur', () {
    final model = CounterModel();
    var notices = 0;
    model.addListener(() => notices++);
    final before = model.state;
    model.publishSameValues();
    expect(notices, 0);
    expect(identical(before, model.state), isTrue);
    model.incrementSecondary();
    expect(notices, 1);
    expect(model.state.secondary, 1);
    expect(before.secondary, 0);
    model.dispose();
  });

  test('final liste referansı elemanları dondurmaz', () {
    final mutable = <String>['A'];
    mutable.add('B');
    expect(mutable, ['A', 'B']);
    final snapshot = List<String>.unmodifiable(mutable);
    mutable.clear();
    expect(snapshot, ['A', 'B']);
    expect(() => snapshot.clear(), throwsUnsupportedError);
  });
}
