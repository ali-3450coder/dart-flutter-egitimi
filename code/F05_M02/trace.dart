void origin() {
  throw FormatException('Kaynak hata');
}

void relay(bool reset) {
  try {
    origin();
  } catch (e) {
    print('İç katman gözledi');
    if (reset) {
      throw e;
    }
    rethrow;
  } finally {
    print('İç temizlik');
  }
}

void main(List<String> args) {
  final reset = args.isNotEmpty && args.first == 'reset';
  try {
    relay(reset);
  } catch (e, s) {
    print('Dış katman: $e');
    print('İlk çerçeve: ${s.toString().split('\n').first.trim()}');
    print('Kaynak korunuyor: ${s.toString().contains('origin (')}');
  }
}
