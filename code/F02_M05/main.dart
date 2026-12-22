void main() {
  final names = <String>['Ada', 'Ece', 'Ada'];
  print(names.length);
  print(names[0]);
  names[1] = 'İpek';
  names.add('Can');
  names.insert(1, 'Oya');
  print(names);
  print(names.remove('Ada'));
  print(names.removeAt(1));
  print(names);
  for (var i = 0; i < names.length; i++) {
    print('$i: ${names[i]}');
  }
  for (final name in names) {
    print(name);
  }
  final empty = <int>[];
  print(empty.isEmpty);
}
