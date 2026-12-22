Future<void> main() async {
  final values = Stream<int>.fromIterable([1, -2, 3]);
  await for (final value in values) {
    print(value);
  }
}
