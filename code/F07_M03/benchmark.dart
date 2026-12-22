import 'dart:convert';

import 'workload.dart';

int median(List<int> values) {
  if (values.isEmpty || values.length.isEven) {
    throw ArgumentError('tek ve pozitif örnek sayısı gerekir');
  }
  final ordered = List<int>.of(values)..sort();
  return ordered[ordered.length ~/ 2];
}

void main() {
  const rounds = 10000;
  const expected = 4796130000;
  final jobs = <String, int Function(int)>{
    'repeated': repeatedScan,
    'reuse': reuseScan,
  };
  for (var warmup = 0; warmup < 2; warmup++) {
    for (final job in jobs.values) {
      if (job(rounds) != expected) throw StateError('ısınma sonucu yanlış');
    }
  }
  final samples = <String, List<int>>{'repeated': [], 'reuse': []};
  for (var turn = 0; turn < 5; turn++) {
    final order = turn.isEven ? ['repeated', 'reuse'] : ['reuse', 'repeated'];
    for (final name in order) {
      final watch = Stopwatch()..start();
      final result = jobs[name]!(rounds);
      watch.stop();
      if (result != expected) throw StateError('sonuç yanlış');
      samples[name]!.add(watch.elapsedMicroseconds);
    }
  }
  print(
    jsonEncode({
      'rounds': rounds,
      'result': expected,
      'samples_us': samples,
      'median_us': {
        for (final name in samples.keys) name: median(samples[name]!),
      },
    }),
  );
}
