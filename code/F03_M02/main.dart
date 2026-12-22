int subtract(int left, int right) {
  return left - right;
}

int advance(int value, int step) {
  value = value + step;
  return value;
}

void appendLabel(List<String> labels, String label) {
  labels.add(label);
}

void main() {
  print(subtract(9, 4));
  print(subtract(4, 9));
  final start = 10;
  print(advance(start, 3));
  print(start);
  final labels = <String>['İlk'];
  appendLabel(labels, 'Çağrı');
  print(labels);
}
