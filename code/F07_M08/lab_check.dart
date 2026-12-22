import 'wrong.dart' as wrong;
import '../../cozumler/F07_M08/lab.dart' as fixed;

void requireEqual(int actual, int expected) {
  if (actual != expected) {
    throw StateError('ortalama sözleşmesi: beklenen=$expected gerçek=$actual');
  }
}

void main() {
  var red = false;
  try {
    requireEqual(wrong.meanFloor([1, 1]), 1);
  } on StateError catch (error) {
    if (error.message != 'ortalama sözleşmesi: beklenen=1 gerçek=0') rethrow;
    red = true;
    print('RED: $error');
  }
  if (!red) throw StateError('kusur tetiklenmedi');
  requireEqual(fixed.meanFloor([1, 1]), 1);
  requireEqual(fixed.meanFloor([1, 2]), 1);
  requireEqual(fixed.meanFloor([0]), 0);
  requireEqual(fixed.meanFloor([10000, 10000]), 10000);
  requireEqual(fixed.meanFloor([2, 2, 3]), 2);
  for (final input in [
    <int>[],
    [-1],
    [10001],
  ]) {
    var rejected = false;
    try {
      fixed.meanFloor(input);
    } on ArgumentError {
      rejected = true;
    }
    if (!rejected) throw StateError('geçersiz girdi kabul edildi');
  }
  print('GREEN: sonuç, boş ve sınır girdileri doğrulandı');
}
