typedef Outcome = ({String status, String? value});

Outcome readSummary(String? cached, String? Function() fetch, int limit) {
  if (limit < 1 || limit > 5) throw ArgumentError('Deneme sayısı geçersiz.');
  for (var n = 0; n < limit; n++) {
    final live = fetch();
    if (live != null) return (status: 'live', value: live);
  }
  return (status: cached == null ? 'unavailable' : 'cached', value: cached);
}

void main() {
  var calls = 0;
  final result = readSummary('Bakım özeti', () {
    calls++;
    return null;
  }, 2);
  print('${result.status}: ${result.value} ($calls çağrı)');
}
