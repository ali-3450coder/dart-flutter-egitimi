void main() {
  final watch = Stopwatch();
  watch.start();
  var total = 0;
  for (var value = 1; value <= 1000; value++) {
    total += value;
  }
  watch.stop();
  print('sonuç: $total');
  print('ölçüm_us: ${watch.elapsedMicroseconds}');
}
