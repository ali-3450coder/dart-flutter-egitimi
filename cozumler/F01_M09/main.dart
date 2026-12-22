void show(Object? value) {
  if (value is String) {
    print(value.length);
  } else {
    print('Metin değil');
  }
}

void main() {
  show('Dart');
  show(7);
  show(null);
}
