void main() {
  final first = <int>{1, 2, 3};
  final second = <int>{3, 4};
  print(first.intersection(second));
  print(first.union(second));
  print(first.difference(second));
  print(second.difference(first));
  print(first.containsAll(<int>{1, 3}));
  print(first.containsAll(<int>{}));
  print(first);
}
