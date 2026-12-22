import 'dart:convert';
import 'dart:isolate';

const size = 300000;
const repetitions = 5;
const warmups = 2;

int calculate() {
  var total = 0;
  for (var value = 1; value <= size; value++) {
    total += value * value;
  }
  return total;
}

int median(List<int> values) {
  if (values.isEmpty || values.length.isEven) {
    throw ArgumentError('tek sayıda ve en az bir örnek gerekir');
  }
  final ordered = List<int>.of(values)..sort();
  return ordered[ordered.length ~/ 2];
}

Future<void> main() async {
  final expected = size * (size + 1) * (2 * size + 1) ~/ 6;
  for (var attempt = 0; attempt < warmups; attempt++) {
    if (calculate() != expected ||
        await Isolate.run<int>(calculate) != expected) {
      throw StateError('ısınma sonucu yanlış');
    }
  }
  final samples = <String, List<int>>{'direct': [], 'isolate': []};
  final watch = Stopwatch();
  for (var attempt = 0; attempt < repetitions; attempt++) {
    final modes = attempt.isEven
        ? ['direct', 'isolate']
        : ['isolate', 'direct'];
    for (final mode in modes) {
      watch.reset();
      watch.start();
      final int result;
      if (mode == 'direct') {
        result = calculate();
      } else {
        result = await Isolate.run<int>(calculate);
      }
      watch.stop();
      if (result != expected) throw StateError('eşit iş sonucu doğrulanmadı');
      samples[mode]!.add(watch.elapsedMicroseconds);
    }
  }
  print(
    jsonEncode({
      'size': size,
      'repetitions': repetitions,
      'warmups': warmups,
      'result': expected,
      'direct_us': samples['direct'],
      'isolate_us': samples['isolate'],
      'direct_median_us': median(samples['direct']!),
      'isolate_median_us': median(samples['isolate']!),
    }),
  );
}
