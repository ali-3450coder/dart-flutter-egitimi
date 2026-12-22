void main() {
  final rows = <List<int>>[
    <int>[1],
    <int>[2],
  ];
  final copy = List<List<int>>.of(rows);
  final frozen = List<List<int>>.unmodifiable(rows);
  copy[0].add(9);
  copy.add(<int>[3]);
  print(rows);
  print(copy);
  frozen[1].add(8);
  print(rows);
  final repeated = List<List<int>>.filled(2, <int>[]);
  repeated[0].add(7);
  print(repeated);
  final separate = <List<int>>[];
  for (var i = 0; i < 2; i++) {
    separate.add(<int>[]);
  }
  separate[0].add(7);
  print(separate);
}
