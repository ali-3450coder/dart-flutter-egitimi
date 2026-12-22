void main() {
  final visits = <String>['Ada', 'Ece', 'Ada', 'Can', 'Ece'];
  final seen = <String>{};
  for (final name in visits) {
    if (seen.add(name)) {
      print('Yeni: $name');
    } else {
      print('Tekrar: $name');
    }
  }
  print(seen.length);
}
