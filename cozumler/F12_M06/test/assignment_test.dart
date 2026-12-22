import 'package:flutter_test/flutter_test.dart';
import 'package:selection_lab/selection_model.dart';

void main() {
  test('çıkarma sıfırda durur ve yalnız değişimde bildirir', () {
    final model = SelectionModel();
    var notices = 0;
    model.addListener(() => notices++);
    model.remove();
    expect(model.count, 0);
    expect(notices, 0);
    model.add();
    model.add();
    model.remove();
    expect(model.count, 1);
    model.remove();
    model.remove();
    expect(model.count, 0);
    expect(notices, 4);
    model.dispose();
  });
}
