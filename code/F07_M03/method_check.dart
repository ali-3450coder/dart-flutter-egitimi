import 'benchmark.dart' show median;
import 'workload.dart';

void main() {
  for (final rounds in [0, 1, 2]) {
    final expected = 479613 * rounds;
    if (repeatedScan(rounds) != expected || reuseScan(rounds) != expected) {
      throw StateError('iş sonucu yanlış');
    }
  }
  var rejected = 0;
  for (final job in [repeatedScan, reuseScan]) {
    try {
      job(-1);
    } on RangeError {
      rejected++;
    }
  }
  for (final values in [
    <int>[],
    [1, 2],
  ]) {
    try {
      median(values);
    } on ArgumentError {
      rejected++;
    }
  }
  final values = [9, 1, 5];
  if (rejected != 4 || median(values) != 5 || '$values' != '[9, 1, 5]') {
    throw StateError('yöntem denetimi yanlış');
  }
  print('iş doğruluğu, sınırlar ve medyan doğrulandı');
}
