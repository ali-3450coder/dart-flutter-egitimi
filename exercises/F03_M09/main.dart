void sumAndPrint(List<int> values) {
  final total = values.fold(0, (sum, value) => sum + value);
  print(total);
}

void main() {
  sumAndPrint(<int>[1, 2]);
}
