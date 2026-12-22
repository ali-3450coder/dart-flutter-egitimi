extension CleanLabel on String {
  String label() => '[${trim()}]';
}

extension type ItemId(int value) {
  String get label => 'ürün:$value';
}

void main() {
  print(' Dart '.label());
  print(ItemId(7).label);
}
