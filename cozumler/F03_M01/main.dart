int firstNegative(List<int> values) {
  for (final value in values) {
    if (value < 0) {
      return value;
    }
  }
  return 0;
}

void main() {
  print(firstNegative(<int>[2, -3, -8]));
  print(firstNegative(<int>[]));
  print(firstNegative(<int>[0, 4]));
  print(firstNegative(<int>[-1]));
}
