void main() {
  const size = 5;
  var wrongResult = 0;
  for (var value = 1; value <= size; value++) {
    wrongResult += value;
  }
  final expected = size * (size + 1) * (2 * size + 1) ~/ 6;
  if (wrongResult != expected) {
    throw StateError('eşit iş sonucu doğrulanmadı');
  }
  print('ölçümü yayınla');
}
