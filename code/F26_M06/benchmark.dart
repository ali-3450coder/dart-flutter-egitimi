import 'main.dart' as subject;

void main() {
  var total = 0;
  void batch(int iterations) {
    for (var i = 0; i < iterations; i++) {
      final result = subject.readSummary('Yerel veri', () => null, 2);
      if (result.status == 'cached') total++;
    }
  }

  batch(1000);
  final samples = <int>[];
  for (var i = 0; i < 21; i++) {
    final watch = Stopwatch()..start();
    batch(10000);
    watch.stop();
    samples.add(watch.elapsedMicroseconds);
  }
  if (total != 211000) throw StateError('Ölçülen iş yükü uyuşmadı.');
  samples.sort();
  print('Parti: 10000 karar, örnek: 21, ISINMA: 1000 karar');
  print('p50: ${samples[10]} µs/parti');
  print('p95: ${samples[19]} µs/parti');
}
