List<int> filterByList(List<int> events, List<int> allowed) {
  return [
    for (final event in events)
      if (allowed.contains(event)) event,
  ];
}

List<int> filterBySet(List<int> events, List<int> allowed) {
  final index = allowed.toSet();
  return [
    for (final event in events)
      if (index.contains(event)) event,
  ];
}

Map<int, int> frequencies(List<int> events) {
  final counts = <int, int>{};
  for (final event in events) {
    counts[event] = (counts[event] ?? 0) + 1;
  }
  return counts;
}

void main() {
  final events = [3, 1, 3, 2, 1];
  final allowed = [3, 1, 1];
  print('list: ${filterByList(events, allowed)}');
  print('set: ${filterBySet(events, allowed)}');
  print('frekans: ${frequencies(events)}');
  print('ilk: ${events[0]}');
}
