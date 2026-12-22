class ScanResult {
  final bool found;
  final int comparisons;
  const ScanResult(this.found, this.comparisons);
}

ScanResult scan(List<int> values, int target) {
  var comparisons = 0;
  for (final value in values) {
    comparisons++;
    if (value == target) return ScanResult(true, comparisons);
  }
  return ScanResult(false, comparisons);
}

void main() {
  for (final n in [4, 8, 16]) {
    final values = List<int>.generate(n, (index) => index);
    final queries = List<int>.filled(n, -1);
    var comparisons = 0;
    var listHits = 0;
    for (final query in queries) {
      final result = scan(values, query);
      comparisons += result.comparisons;
      if (result.found) listHits++;
    }
    final index = <int>{};
    var buildCalls = 0;
    for (final value in values) {
      index.add(value);
      buildCalls++;
    }
    var lookupCalls = 0;
    var setHits = 0;
    for (final query in queries) {
      lookupCalls++;
      if (index.contains(query)) setHits++;
    }
    if (listHits != 0 || setHits != 0) throw StateError('sonuç yanlış');
    print(
      'n=$n q=${queries.length} listCompare=$comparisons '
      'setBuild=$buildCalls setLookup=$lookupCalls hits=$setHits',
    );
  }
}
