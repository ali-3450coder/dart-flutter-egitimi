void replaceIfValid(List<int> values, int index, int value) {
  if (index >= 0 && index < values.length) {
    values[index] = value;
  } else {
    print('Geçersiz indeks: $index');
  }
}

void main() {
  final values = <int>[10, 20];
  replaceIfValid(values, -1, 7);
  replaceIfValid(values, 0, 7);
  replaceIfValid(values, 2, 7);
  print(values);
  replaceIfValid(<int>[], 0, 7);
}
