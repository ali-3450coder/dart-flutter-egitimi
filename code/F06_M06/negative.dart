Future<void> main() async {
  final values = Stream<String>.fromIterable(['hata']).map<int>(int.parse);
  await for (final value in values) {
    print(value);
  }
}
