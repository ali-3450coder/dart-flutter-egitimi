void work() {
  throw FormatException('Asıl hata');
}

void cleanup() {
  throw StateError('İkincil hata');
}

void boundary() {
  try {
    work();
  } catch (e) {
    try {
      cleanup();
    } catch (cleanupFailure) {
      print('İkincil hata kaydedildi: ${cleanupFailure is StateError}');
    }
    rethrow;
  }
}

void main() {
  try {
    boundary();
  } on FormatException catch (e, s) {
    print('Korunan: ${e.message}');
    print('Kaynak work: ${s.toString().contains('work (')}');
  }
}
