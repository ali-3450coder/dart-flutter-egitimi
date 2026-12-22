Never missingText() {
  throw StateError('Metin gerekli');
}

String requireText(Object? value) {
  if (value is String) {
    return value;
  }
  missingText();
}

void main() {
  final text = requireText('Dart');
  print(text);
}
