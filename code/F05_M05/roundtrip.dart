import 'dart:convert';
import 'dart:io';

import 'lab.dart';

void main() {
  final root = newLab();
  try {
    final file = File('${root.path}${Platform.pathSeparator}text.txt');
    const text = 'İstanbul, Çağrı 😀';
    file.writeAsStringSync(text, encoding: utf8);
    final bytes = file.readAsBytesSync();
    final decoded = utf8.decode(bytes, allowMalformed: false);
    print('UTF-8 turu: ${decoded == text}');
    print(
      'Byte sayısı String uzunluğundan büyük: ${bytes.length > text.length}',
    );
    print('Metin okuma: ${file.readAsStringSync(encoding: utf8)}');
    file.writeAsBytesSync([0xc3, 0x28]);
    try {
      utf8.decode(file.readAsBytesSync(), allowMalformed: false);
    } on FormatException {
      print('Bozuk UTF-8 reddedildi');
    }
    print(
      'Kayıplı görünüm: ${utf8.decode(file.readAsBytesSync(), allowMalformed: true)}',
    );
  } finally {
    removeLab(root);
  }
}
