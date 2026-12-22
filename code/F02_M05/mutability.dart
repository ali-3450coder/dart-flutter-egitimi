void main() {
  final fixed = List<int>.filled(2, 0);
  fixed[1] = 7;
  print(fixed);
  final growing = List<int>.filled(2, 0, growable: true);
  growing.add(9);
  print(growing);
  final original = <int>[1, 2];
  final alias = original;
  final copy = List<int>.of(original);
  final frozen = List<int>.unmodifiable(original);
  alias[0] = 8;
  copy.add(3);
  print(original);
  print(copy);
  print(frozen);
  const constants = <int>[4, 5];
  print(constants);
}
