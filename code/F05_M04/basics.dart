import 'dart:io';

import 'lab.dart';

void main() {
  final root = newLab();
  try {
    final separator = Platform.pathSeparator;
    final folder = Directory('${root.path}${separator}reports');
    final file = File('${folder.path}${separator}note.txt');
    print('Dosya başvurusu oluşturmak yetti mi: ${file.existsSync()}');
    file.createSync(recursive: true, exclusive: true);
    print('Dosya ve üstü var: ${file.existsSync() && folder.existsSync()}');
    print(
      'Tür file: ${FileSystemEntity.typeSync(file.path) == FileSystemEntityType.file}',
    );
    final misleading = Directory('${root.path}${separator}fake.txt');
    misleading.createSync();
    print('txt uzantısı dosya mı: ${File(misleading.path).existsSync()}');
    print('Aynı yol directory mi: ${misleading.existsSync()}');
    final relative = File('imaginary.txt');
    print('Göreli mi: ${!relative.isAbsolute}');
    print('Absolute mutlak mı: ${relative.absolute.isAbsolute}');
    print('URI şeması: ${file.uri.scheme}');
    final entries = root.listSync(recursive: true, followLinks: false);
    print('Listelenen öğe: ${entries.length}');
    try {
      folder.deleteSync();
    } on FileSystemException catch (e) {
      print('Dolu klasör reddi: ${e.path == folder.path}');
    }
    file.deleteSync();
    folder.deleteSync();
    print('Dosya silindi: ${!file.existsSync()}');
  } finally {
    removeLab(root);
  }
}
