import 'main.dart';

void main() {
  if (sumBytes([0]) != 0 ||
      sumBytes([255, 255]) != 510 ||
      sumBytes(List<int>.filled(16, 255)) != 4080) {
    throw StateError('geçerli toplam');
  }
  for (final bytes in [
    <int>[],
    List<int>.filled(17, 1),
    [-1],
    [256],
  ]) {
    var rejected = false;
    try {
      sumBytes(bytes);
    } on RangeError {
      rejected = true;
    }
    if (!rejected) throw StateError('hatalı girdinin reddi');
  }
  print('ödev: uç değerler ve hatalı girdiler doğrulandı');
}
