int mark() {
  print('Argüman hesaplandı');
  return 9;
}

void fill(List<int>? target) {
  target
    ?..add(mark())
    ..add(3);
  print(target);
}

void main() {
  final values = <int>[]
    ..add(1)
    ..add(2)
    ..[0] = 7;
  print(values);
  fill(null);
  fill(<int>[]);
}
