import 'dart:io';

void writeNote(File file, bool failUse) {
  final handle = file.openSync(mode: FileMode.write);
  handle.writeStringSync('ilk parça');
  if (failUse) throw FileSystemException('Deneme kullanma hatası');
  // Görev: kullanım satırlarını try, kapatmayı finally içine al.
  handle.closeSync();
  print('Kapatıldı');
}

void main() {
  final root = Directory.fromUri(Platform.script.resolve('.'))
      .createTempSync('f05m06_practice_');
  try {
    final file = File('${root.path}${Platform.pathSeparator}note.txt');
    // Önce kapatma yapısını düzelt; ardından true ile hata yolunu dene.
    writeNote(file, false);
  } on FileSystemException {
    print('Kullanma reddedildi');
  } finally {
    root.deleteSync(recursive: true);
  }
}
