bool nonNegative(int value) {
  return value >= 0;
}

int doubled(int value) {
  return value * 2;
}

int add(int total, int value) {
  return total + value;
}

int sumSelected(List<int> source) {
  return source.where(nonNegative).map(doubled).fold<int>(0, add);
}

void main() {
  final source = <int>[-1, 2, 0, 3];
  print(source.where(nonNegative).map(doubled).toList());
  print(sumSelected(source));
  print(sumSelected(<int>[]));
  print(source);
}
