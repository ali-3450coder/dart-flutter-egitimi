int sumBytes(List<int> bytes) {
  if (bytes.isEmpty || bytes.length > 16) {
    throw RangeError.range(bytes.length, 1, 16, 'length');
  }
  var total = 0;
  for (final value in bytes) {
    if (value < 0 || value > 255) {
      throw RangeError.range(value, 0, 255, 'byte');
    }
    total += value;
  }
  return total;
}

void main() {
  print('toplam: ${sumBytes([1, 2, 3, 4])}');
}
