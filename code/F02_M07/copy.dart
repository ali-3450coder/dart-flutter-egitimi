void main() {
  final original = <String, int>{'Ada': 1};
  final copy = Map<String, int>.of(original);
  final frozen = Map<String, int>.unmodifiable(original);
  original['Ada'] = 2;
  copy['Ece'] = 3;
  print(original);
  print(copy);
  print(frozen);
  print(original == copy);
}
