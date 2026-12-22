bool positive(int value) {
  return value > 0;
}

int tripled(int value) {
  return value * 3;
}

int add(int total, int value) {
  return total + value;
}

void main() {
  final values = <int>[-2, 1, 0, 4];
  final result = values.where(positive).map(tripled).toList();
  print(result);
  print(result.fold<int>(0, add));
  print(values);
}
