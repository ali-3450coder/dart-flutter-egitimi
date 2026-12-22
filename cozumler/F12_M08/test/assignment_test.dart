import 'package:flutter_test/flutter_test.dart';
import 'package:measure_lab/counter_model.dart';

void main() {
  test('reset snapshot ve no-op sözleşmesi', () {
    final model = CounterModel();
    var notices = 0;
    model.addListener(() => notices++);
    model.reset();
    expect(notices, 0);
    model.incrementPrimary();
    model.incrementSecondary();
    final old = model.state;
    model.reset();
    expect(model.state.primary, 0);
    expect(model.state.secondary, 0);
    expect(old.primary, 1);
    expect(old.secondary, 1);
    expect(notices, 3);
    model.reset();
    expect(notices, 3);
    model.dispose();
  });
}
