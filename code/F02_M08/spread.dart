List<int> combined(List<int> base, List<int>? extra) {
  return <int>[...base, ...?extra];
}

void main() {
  final base = <int>[1, 2];
  List<int>? extra;
  final flat = <int>[0, ...base, ...?extra, 3];
  final nested = <List<int>>[base];
  print(flat);
  print(nested);
  extra = <int>[4, 5];
  print(combined(base, extra));
  print(<int>{...base, ...base});
  final defaults = <String, int>{'port': 80, 'tries': 1};
  final overrides = <String, int>{'port': 8080};
  print(<String, int>{...defaults, ...overrides});
  base.add(9);
  print(flat);
  print(nested);
}
