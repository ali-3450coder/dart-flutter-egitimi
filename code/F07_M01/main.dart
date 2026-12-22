int total(List<int> values) {
  var result = 0;
  for (final value in values) {
    result += value;
  }
  return result;
}

void main() {
  final result = total([2, 3, 5]);
  if (result != 10) throw StateError('toplam değişti');
  print('toplam: $result');
}
