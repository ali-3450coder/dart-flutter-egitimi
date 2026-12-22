int doubled(int value) {
  print('Dönüştür: $value');
  return value * 2;
}

void main() {
  final source = <int>[1, 2];
  final lazy = source.map(doubled);
  print('Kuruldu');
  print(lazy.toList());
  print(lazy.toList());
  final saved = lazy.toList();
  source.add(3);
  print(saved);
  print(lazy.toList());
}
