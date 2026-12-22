import 'dart:convert';
import 'dart:io';

import 'lab.dart';
import 'save.dart';

void main() {
  final root = newLab();
  try {
    final target = File('${root.path}${Platform.pathSeparator}note.txt');
    target.writeAsStringSync('ESKİ', encoding: utf8);
    final handle = target.openSync(mode: FileMode.write);
    try {
      encodeNote(' ');
    } on FormatException {
      print('Geç doğrulama sonrası byte: ${handle.lengthSync()}');
    } finally {
      handle.closeSync();
    }
    target.writeAsStringSync('ESKİ', encoding: utf8);
    try {
      saveNote(root, ' ', []);
    } on FormatException {
      print('Erken doğrulama: ${target.readAsStringSync(encoding: utf8)}');
    }
    final events = <String>[];
    try {
      saveNote(root, 'Çağrı 😀', events, fault: Fault.write);
    } on FileSystemException catch (error) {
      print(error.message);
      print('Yazma hatasında eski: ${target.readAsStringSync(encoding: utf8)}');
      print('Kapatıldı: ${events.contains('kapandı')}');
    }
    events.clear();
    saveNote(root, 'Çağrı 😀', events);
    print('Başarı: ${target.readAsStringSync(encoding: utf8)}');
    print('Sıra: ${events.join(' > ')}');
  } finally {
    removeLab(root);
  }
}
