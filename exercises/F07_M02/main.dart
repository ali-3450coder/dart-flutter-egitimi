Future<void> useResource(bool fail, Future<void> Function() release) async {
  // Öğrenci kopyasında release çağrısını finally içine taşı.
  if (fail) throw FormatException('iş başarısız');
  await release();
}

Future<void> main() async {
  var releases = 0;
  try {
    await useResource(true, () async {
      releases++;
    });
  } on FormatException {
    print('iş hatası sahiplenildi');
  }
  print('bırakma sayısı: $releases');
}
