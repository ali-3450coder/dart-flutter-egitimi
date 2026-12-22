// Faz kabulünün doğru fakat henüz iyileştirilmemiş başlangıcı.
List<int> reportTotals(List<int> codes, List<int> amounts, List<int> queries) {
  if (codes.length != amounts.length) throw ArgumentError('uzunluklar farklı');
  if (codes.length > 50000 || queries.length > 50000) {
    throw RangeError('en fazla 50000 kayıt/sorgu');
  }
  for (final code in [...codes, ...queries]) {
    if (code < 0 || code > 255) throw RangeError.range(code, 0, 255, 'code');
  }
  for (final amount in amounts) {
    if (amount < 0 || amount > 100) {
      throw RangeError.range(amount, 0, 100, 'amount');
    }
  }
  final result = <int>[];
  for (final query in queries) {
    var total = 0;
    for (var index = 0; index < codes.length; index++) {
      if (codes[index] == query) total += amounts[index];
    }
    result.add(total);
  }
  return result;
}

void main() {
  print('başlangıç: ${reportTotals([2, 1, 2], [5, 7, 3], [2, 9, 2, 1])}');
}
