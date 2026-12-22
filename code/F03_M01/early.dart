int firstPositive(List<int> values) {
  for (final value in values) {
    if (value > 0) {
      return value;
    }
  }
  return 0;
}

void showPositive(int value) {
  if (value <= 0) {
    return;
  }
  print('Pozitif: $value');
}

void main() {
  print(firstPositive(<int>[-2, 3, 5]));
  print(firstPositive(<int>[]));
  showPositive(0);
  showPositive(4);
}
