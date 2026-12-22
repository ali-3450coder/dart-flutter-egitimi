import 'dart:convert';

import 'workload.dart';

void main() {
  const rounds = 2000;
  const expected = 10000000;
  for (var warmup = 0; warmup < 2; warmup++) {
    if (runLab(rounds) != expected) throw StateError('ısınma sonucu');
  }
  final samples = <int>[];
  for (var turn = 0; turn < 5; turn++) {
    final watch = Stopwatch()..start();
    final result = runLab(rounds);
    watch.stop();
    if (result != expected) throw StateError('ölçüm sonucu');
    samples.add(watch.elapsedMicroseconds);
  }
  final ordered = List<int>.of(samples)..sort();
  print(
    jsonEncode({
      'rounds': rounds,
      'result': expected,
      'samples_us': samples,
      'median_us': ordered[ordered.length ~/ 2],
    }),
  );
}
