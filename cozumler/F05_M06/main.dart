import 'dart:convert';
import 'dart:io';

import '../../code/F05_M06/lab.dart';
import '../../code/F05_M06/save.dart';

void main() {
  final root = newLab();
  try {
    final file = File('${root.path}${Platform.pathSeparator}note.txt');
    file.writeAsStringSync('ESKİ', encoding: utf8);
    for (final fault in [Fault.write, Fault.commit, Fault.none]) {
      final events = <String>[];
      try {
        saveNote(root, 'Yeni İ😀', events, fault: fault);
        print('Commit başarılı');
      } on FileSystemException {
        print('Ret: ${fault.name}');
      }
      print(file.readAsStringSync(encoding: utf8));
      final stage = File('${root.path}${Platform.pathSeparator}note.pending');
      print('Staging kaldı: ${stage.existsSync()}');
    }
    file.writeAsStringSync('ESKİ', encoding: utf8);
    try {
      saveNote(root, ' ', []);
    } on FormatException {
      print('Ret: girdi');
    }
    print(file.readAsStringSync(encoding: utf8));
    final stage = File('${root.path}${Platform.pathSeparator}note.pending');
    print('Staging kaldı: ${stage.existsSync()}');
  } finally {
    removeLab(root);
  }
}
