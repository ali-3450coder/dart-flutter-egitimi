List<int> nonNegativeCopy(List<int> values) {
  final result = <int>[];
  for (final value in values) {
    if (value >= 0) result.add(value);
  }
  return result;
}

void main() {
  final source = <int>[0, -1, 3];
  print(nonNegativeCopy(source));
  print(source);
}
