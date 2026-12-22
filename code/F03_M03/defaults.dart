String selectMode({String? mode = 'auto'}) {
  if (mode == null) {
    return 'Kapalı';
  }
  return mode;
}

String tag(String text, {String prefix = 'Bilgi'}) {
  return '$prefix: $text';
}

void main() {
  print(selectMode());
  print(selectMode(mode: null));
  print(selectMode(mode: 'manual'));
  print(selectMode(mode: ''));
  print(tag('Başladı'));
  print(tag('Bitti', prefix: 'Sonuç'));
}
