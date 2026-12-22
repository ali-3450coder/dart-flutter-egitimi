void showType(Object? value) {
  if (value is String) {
    print(value.length);
  } else {
    print(value is! String);
  }
}

void showCast(Object? value) {
  final text = value as String;
  print(text.length);
}

void main() {
  showType('Dart');
  showType(7);
  showType(null);
  showCast('Ada');
}
