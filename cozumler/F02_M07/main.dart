void main() {
  final items = <String>['Kalem', 'Defter', 'Kalem', 'Silgi'];
  final counts = <String, int>{};
  for (final item in items) {
    counts[item] = (counts[item] ?? 0) + 1;
  }
  for (final entry in counts.entries) {
    print('${entry.key}: ${entry.value}');
  }
  print(counts['Boya'] ?? 0);
}
