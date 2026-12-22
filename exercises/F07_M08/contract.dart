import 'main.dart';

void check(List<int> actual, List<int> expected) {
  if (actual.length != expected.length) throw StateError('sonuç uzunluğu');
  for (var index = 0; index < expected.length; index++) {
    if (actual[index] != expected[index])
      throw StateError('sonuç sırası/tutar');
  }
}

void main() {
  check(reportTotals([2, 1, 2], [5, 7, 3], [2, 9, 2, 1]), [8, 0, 8, 7]);
  check(reportTotals([], [], [0, 255]), [0, 0]);
  check(reportTotals([255, 0], [100, 0], []), []);
  check(reportTotals([255, 255], [100, 0], [255]), [100]);
  final codes = [2, 1, 2];
  final amounts = [5, 7, 3];
  final queries = [2, 1, 2];
  check(reportTotals(codes, amounts, queries), [8, 7, 8]);
  check(codes, [2, 1, 2]);
  check(amounts, [5, 7, 3]);
  check(queries, [2, 1, 2]);
  check(
    reportTotals(List<int>.filled(50000, 255), List<int>.filled(50000, 100), [
      255,
    ]),
    [5000000],
  );
  var mismatchRejected = false;
  try {
    reportTotals([1], [], []);
  } on RangeError {
    throw StateError('uzunluk uyumsuzluğu aralık hatası değildir');
  } on ArgumentError {
    mismatchRejected = true;
  }
  if (!mismatchRejected) throw StateError('uzunluk uyuşmazlığı kabul edildi');
  final invalidJobs = <void Function()>[
    () => reportTotals([-1], [1], []),
    () => reportTotals([256], [1], []),
    () => reportTotals([1], [-1], []),
    () => reportTotals([1], [101], []),
    () => reportTotals([], [], [256]),
    () => reportTotals(
      List<int>.filled(50001, 1),
      List<int>.filled(50001, 1),
      [],
    ),
    () => reportTotals([], [], List<int>.filled(50001, 1)),
  ];
  for (final job in invalidJobs) {
    var rejected = false;
    try {
      job();
    } on RangeError {
      rejected = true;
    }
    if (!rejected) throw StateError('hatalı girdi reddedilmedi');
  }
  print(
    'başlangıç sözleşmesi: sıra/tekrar, boş, girdi korunumu ve sınır reddi',
  );
}
