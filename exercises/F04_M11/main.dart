extension CleanLabel on String {
  String label() => this;
}

extension type ItemId(int value) {
  String get label => '$value';
}

void main() {
  print(' Dart '.label());
  print(ItemId(7).label);
}
