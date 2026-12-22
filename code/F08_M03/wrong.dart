import 'dart:convert';

// Bilerek hatalı: kaynak chunk'ını tamamlanmış UTF-8 metin sanıyor.
Stream<String> wrongChunks(Stream<List<int>> source) async* {
  await for (final chunk in source) {
    yield utf8.decode(chunk, allowMalformed: false);
  }
}
