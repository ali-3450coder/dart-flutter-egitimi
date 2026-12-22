import 'main.dart';

Map<String, int> summarize(List<Evidence> cases) {
  final tally = <String, int>{};
  for (final evidence in cases) {
    final result = decide(evidence);
    tally[result] = (tally[result] ?? 0) + 1;
  }
  return tally;
}

void main() {
  const cases = [
    (
      networkVerified: true,
      storageMatched: true,
      readAllowed: true,
      citedSourceVisible: true,
    ),
    (
      networkVerified: true,
      storageMatched: true,
      readAllowed: true,
      citedSourceVisible: false,
    ),
    (
      networkVerified: false,
      storageMatched: true,
      readAllowed: true,
      citedSourceVisible: true,
    ),
    (
      networkVerified: true,
      storageMatched: false,
      readAllowed: true,
      citedSourceVisible: true,
    ),
  ];
  final tally = summarize(cases);
  for (final entry in tally.entries) {
    print('${entry.key}: ${entry.value}');
  }
}
