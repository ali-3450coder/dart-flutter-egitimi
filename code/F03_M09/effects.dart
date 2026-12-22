var calls = 0;

int totalAndCount(List<int> values) {
  calls++;
  return values.fold(0, (sum, value) => sum + value);
}

List<int> appendCopy(List<int> values, int extra) => [...values, extra];

void appendInPlace(List<int> values, int extra) {
  values.add(extra);
}

void main() {
  final values = <int>[1, 2];
  print(totalAndCount(values));
  print(totalAndCount(values));
  print(calls);
  print(appendCopy(values, 3));
  print(values);
  appendInPlace(values, 3);
  print(values);
}
