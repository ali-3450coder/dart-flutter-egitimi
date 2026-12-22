void main() {
  final names = <String>['Ada', 'Ece'];
  for (final pair in names.indexed) {
    print('${pair.$1}: ${pair.$2}');
  }
}
