List<int> signedPair(int value) {
  if (value == 0) {
    return <int>[];
  }
  return <int>[value, -value];
}

void main() {
  final values = <int>[1, 0, 2];
  print(values.map(signedPair).toList());
  print(values.expand(signedPair).toList(growable: false));
}
