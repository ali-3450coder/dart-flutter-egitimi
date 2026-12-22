void causeFailure(String mode) {
  if (mode == 'format') {
    throw FormatException('Tam sayı bekleniyor');
  }
  if (mode == 'other') {
    throw Exception('Başka beklenen hata');
  }
  if (mode == 'bug') {
    throw StateError('İç sözleşme bozuk');
  }
  if (mode == 'legacy') {
    throw 'Eski API hatası';
  }
  print('İş tamam');
}

void dispatch(String mode) {
  try {
    causeFailure(mode);
  } on FormatException catch (e, s) {
    print('Biçim: ${e.message}');
    print('Kaynak izi: ${s.toString().contains('causeFailure')}');
  } on Exception {
    print('Diğer Exception ele alındı');
  } catch (e) {
    final Object failure = e;
    print('Error mı: ${failure is Error}');
    print('String mi: ${failure is String}');
    rethrow;
  } finally {
    print('Sınırdan çıkılıyor');
  }
  print('Akış sürdü');
}

void main(List<String> args) {
  dispatch(args.isEmpty ? 'format' : args.first);
}
