void main() {
  final tags = <String>{'Dart', 'Linux'};
  print(tags.length);
  print(tags.add('Dart'));
  print(tags.add('Ağ'));
  print(tags.contains('Linux'));
  print(tags.contains('linux'));
  print(tags.remove('Linux'));
  print(tags.remove('Yok'));
  for (final tag in tags) {
    print(tag);
  }
  final empty = <String>{};
  print(empty.isEmpty);
}
