List<int> selected(List<int> events, List<int> allowed) {
  final index = allowed.toSet();
  return [
    for (final event in events)
      if (index.contains(event)) event,
  ];
}

void main() {
  print('seçim: ${selected([8, 2, 8, 5, 2], [8, 2, 2])}');
}
