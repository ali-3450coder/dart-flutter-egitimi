import 'dart:io';

void writeNote(File file, bool failUse) {
  final handle = file.openSync(mode: FileMode.write);
  try {
    handle.writeStringSync('ilk parça');
    if (failUse) throw FileSystemException('Deneme kullanma hatası');
  } finally {
    handle.closeSync();
    print('Kapatıldı');
  }
}

void main() {
  final root = Directory.fromUri(Platform.script.resolve('.'))
      .createTempSync('f05m06_practice_');
  try {
    final file = File('${root.path}${Platform.pathSeparator}note.txt');
    writeNote(file, true);
  } on FileSystemException {
    print('Kullanma reddedildi');
  } finally {
    root.deleteSync(recursive: true);
  }
}
