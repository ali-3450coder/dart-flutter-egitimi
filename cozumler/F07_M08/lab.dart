@pragma('vm:never-inline')
int meanFloor(List<int> values) {
  if (values.isEmpty) throw ArgumentError('boş liste');
  var total = 0;
  for (final value in values) {
    if (value < 0 || value > 10000) {
      throw RangeError.range(value, 0, 10000, 'value');
    }
    total += value;
  }
  return total ~/ values.length;
}
