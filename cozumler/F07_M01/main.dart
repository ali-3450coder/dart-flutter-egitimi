int total(List<int> values) {
  var result = 0;
  for (final value in values) {
    result += value;
  }
  return result;
}

void main() {
  if (total([]) != 0) throw StateError('boş liste');
  if (total([-2, 5]) != 3) throw StateError('negatif değer');
  print('boş: 0; karışık: 3');
}
