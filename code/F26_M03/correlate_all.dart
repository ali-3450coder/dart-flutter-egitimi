import 'main.dart';

Map<String, List<String>> correlateAll(List<Event> rows) {
  final bySource = <String, List<Event>>{};
  for (final row in rows) {
    bySource.putIfAbsent(row.source, () => <Event>[]).add(row);
  }
  final links = <String, List<String>>{};
  for (final entry in bySource.entries) {
    final ordered = timeline(entry.value, entry.key);
    for (final center in ordered) {
      final ids = nearby(ordered, center).map((row) => row.id).toList();
      if (ids.isNotEmpty) links[center.id] = ids;
    }
  }
  return links;
}

void main() {
  const rows = [
    (id: 'a', minute: 4, source: 'worker', tag: 'bakım'),
    (id: 'b', minute: 5, source: 'worker', tag: 'bakım'),
    (id: 'c', minute: 9, source: 'worker', tag: 'bakım'),
    (id: 'd', minute: 5, source: 'service', tag: 'bakım'),
    (id: 'e', minute: 6, source: 'service', tag: 'kontrol'),
  ];
  final links = correlateAll(rows);
  for (final id in ['a', 'b', 'c', 'd', 'e']) {
    print('$id -> ${links[id] ?? []}');
  }
}
