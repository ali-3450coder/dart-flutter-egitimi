bool positive(int value) {
  print('Sına: $value');
  return value > 0;
}

void main() {
  print(<int>[-1, 2, 3].any(positive));
  print(<int>[1, 0, 3].every(positive));
  print(<int>[].any(positive));
  print(<int>[].every(positive));
}
