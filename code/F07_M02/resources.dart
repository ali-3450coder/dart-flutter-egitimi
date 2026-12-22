import 'dart:convert';
import 'dart:io';

Future<void> scenario(bool fail) async {
  final directory = await Directory.systemTemp.createTemp('dart_lifetime_');
  try {
    final file = File('${directory.path}/note.txt');
    final handle = await file.open(mode: FileMode.write);
    var closed = false;
    try {
      try {
        await handle.writeString('öğrenme', encoding: utf8);
        if (fail) throw FormatException('iş başarısız');
      } finally {
        await handle.close();
        closed = true;
      }
    } on FormatException catch (error) {
      if (!fail || error.message != 'iş başarısız') rethrow;
      print('hata sahiplenildi: ${error.message}');
    }
    if (!closed) throw StateError('close tamamlanmadı');
    var rejected = false;
    try {
      await handle.position();
    } on FileSystemException {
      rejected = true;
    }
    if (!rejected) throw StateError('kapalı dosya kullanıldı');
    if (await file.readAsString(encoding: utf8) != 'öğrenme') {
      throw StateError('metin bozuldu');
    }
    print('${fail ? 'hata' : 'başarı'}: close tamam; kapalı erişim reddedildi');
  } finally {
    await directory.delete(recursive: true);
  }
  if (await directory.exists()) throw StateError('geçici dizin kaldı');
  print('geçici dizin silindi');
}

Future<void> main() async {
  await scenario(false);
  await scenario(true);
}
