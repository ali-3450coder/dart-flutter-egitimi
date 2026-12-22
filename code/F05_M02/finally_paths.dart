int operation(String mode) {
  try {
    print('İş başladı');
    if (mode == 'error' || mode == 'both') {
      throw FormatException('Ana işlem hatası');
    }
    return 7;
  } finally {
    print('Temizlik denendi');
    if (mode == 'cleanup' || mode == 'both') {
      throw StateError('Temizlik hatası');
    }
  }
}

void main(List<String> args) {
  final mode = args.isEmpty ? 'ok' : args.first;
  try {
    final result = operation(mode);
    print('Sonuç: $result');
  } on FormatException catch (e) {
    print('Ana hata: ${e.message}');
  } on StateError catch (e) {
    print('Temizlikte: ${e.message}');
  }
  print('Dış akış sürdü');
}
