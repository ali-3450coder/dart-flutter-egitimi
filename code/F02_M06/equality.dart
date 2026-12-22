void main() {
  final first = <int>{1, 2};
  final second = <int>{2, 1};
  print(first == second);
  print(first.length == second.length && first.containsAll(second));
  final rows = <List<int>>{
    <int>[1],
    <int>[1],
  };
  print(rows.length);
  final numbers = <num>{1, 1.0};
  print(numbers.length);
  final input = <String>['Dart', 'Dart', 'Linux'];
  final unique = Set<String>.of(input);
  final frozen = Set<String>.unmodifiable(unique);
  unique.add('Ağ');
  print(unique);
  print(frozen);
}
