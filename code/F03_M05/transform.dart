typedef IntTransform = int Function(int value);

List<int> transformAll(List<int> values, IntTransform transform) {
  final result = <int>[];
  for (final value in values) {
    result.add(transform(value));
  }
  return result;
}

void main() {
  final values = <int>[1, 2, 3];
  final doubleValue = (int value) => value * 2;
  print(transformAll(values, doubleValue));
  print(values);
  print(
    transformAll(values, (value) {
      if (value < 2) {
        return 0;
      }
      return value + 10;
    }),
  );
  print(transformAll(<int>[], doubleValue));
}
