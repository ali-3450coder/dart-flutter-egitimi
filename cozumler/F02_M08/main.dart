void main() {
  final numbers = <int>[1, 2, 3, 4];
  final result = <int>[
    0,
    for (final number in numbers)
      if (number % 2 == 0) number * 10,
    ...<int>[90, 100],
  ];
  print(result);
}
