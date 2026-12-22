Map<String, int> countVisits(List<String> visits) {
  final counts = <String, int>{};
  for (final name in visits) {
    counts[name] = (counts[name] ?? 0) + 1;
  }
  return counts;
}

void main() {
  print(countVisits(<String>['Ada', 'Ece', 'Ada']));
  print(countVisits(<String>[]));
}
