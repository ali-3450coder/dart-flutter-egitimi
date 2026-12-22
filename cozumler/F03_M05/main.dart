typedef IntPredicate = bool Function(int value);

List<int> selectValues(List<int> values, IntPredicate predicate) {
  final result = <int>[];
  for (final value in values) {
    if (predicate(value)) {
      result.add(value);
    }
  }
  return result;
}

bool isPositive(int value) {
  return value > 0;
}

void main() {
  final values = <int>[-2, 0, 3, 4];
  print(selectValues(values, isPositive));
  print(selectValues(values, (value) => value % 2 == 0));
  print(selectValues(<int>[], isPositive));
  print(values);
}
