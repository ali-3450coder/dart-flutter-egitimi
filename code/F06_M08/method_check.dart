import 'benchmark.dart' as experiment;

void main() {
  final values = [9, 1, 5];
  if (experiment.median(values) != 5 || values.join(',') != '9,1,5') {
    throw StateError('medyan veya kaynak liste koruması yanlış');
  }
  for (final invalid in <List<int>>[
    [],
    [1, 2],
  ]) {
    var rejected = false;
    try {
      experiment.median(invalid);
    } on ArgumentError {
      rejected = true;
    }
    if (!rejected) throw StateError('geçersiz örnek sayısı kabul edildi');
  }
  print('medyan ve örnek sayısı doğrulandı');
}
