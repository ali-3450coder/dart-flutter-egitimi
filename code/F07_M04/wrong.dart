void main() {
  final events = [3, 1, 3, 2, 1];
  final allowed = {3, 1};
  final result = events.toSet().where(allowed.contains).toList();
  print('yanlış: $result');
  if (result.length != 4) throw StateError('tekrarlar kayboldu');
}
