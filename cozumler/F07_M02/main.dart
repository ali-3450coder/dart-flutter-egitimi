Future<void> useResource(bool fail, Future<void> Function() release) async {
  try {
    if (fail) throw FormatException('iş başarısız');
  } finally {
    await release();
  }
}

Future<void> main() async {
  for (final fail in [false, true]) {
    var releases = 0;
    try {
      await useResource(fail, () async {
        releases++;
      });
    } on FormatException {
      print('iş hatası sahiplenildi');
    }
    if (releases != 1) throw StateError('bırakma bir kez olmalı');
    print('bırakma sayısı: $releases');
  }
}
