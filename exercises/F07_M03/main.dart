void main() {
  const rounds = 1000;
  var result = 0;
  final watch = Stopwatch()..start();
  for (var round = 0; round < rounds; round++) {
    for (var value = 1; value <= 10000; value++) {
      result += value % 97;
    }
  }
  watch.stop();
  if (result != 479613000) throw StateError('sonuç yanlış');
  print('sonuç: $result; süre_us: ${watch.elapsedMicroseconds}');
}
