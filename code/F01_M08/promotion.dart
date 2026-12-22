void showLength(String? text) {
  if (text != null) {
    print(text.length);
  } else {
    print('Yok');
  }
}

void main() {
  showLength(null);
  showLength('Dart');
}
